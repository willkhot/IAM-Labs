# Lab 4 — Just-in-Time Access for AI Agent Administration: Agent ID Administrator with PIM + MFA

## Overview

This is a hands-on lab I built in my personal Microsoft Entra ID tenant. It gives a group of admins access to the **Agent ID Administrator** role with no standing privilege. Group members are only **eligible** for the role. To use it they have to activate it in **Privileged Identity Management (PIM)**, give a justification, and pass a fresh **MFA** challenge enforced by a **Conditional Access authentication context**. Every activation and deactivation is sent to **Log Analytics** and can be found with a **KQL** query.

> **Scope note:** this was built and tested in a personal lab tenant, not a production environment. No agent identities were deployed, so I validated access through the permission state of the Agents pages, PIM assignment state, and the audit log instead of managing a live agent.

### The problem

Agent ID Administrator manages agent blueprints, agent identities, and the agent identity lifecycle. As more AI agents get identities in Entra, whoever administers them becomes a high-value target. The agents themselves shouldn't hold powerful admin roles, and the humans who administer them should only get that access **just in time**, with strong authentication and an audit trail.

```text
  Member of PIM-AgentID-Admins             Activate Agent ID Administrator in PIM
  (eligible, nothing active)        ───►   ──────────────────────────────────────
                                           justification + PIM calls auth context c2
                                                          │
                                                          ▼
                                           Conditional Access policy
                                           "PIM - Agent ID Administrator - Require MFA"
                                           (MFA strength, sign-in frequency every time)
                                                          │
                                          no MFA ◄────────┴────────► MFA
                                          role stays off              role active, max 2 hours
                                                                      every event logged to Log Analytics
```

## Objectives

- Assign Agent ID Administrator to a **role-assignable group** as **eligible only**
- Protect activation with a Conditional Access **authentication context** that requires MFA every time
- Require justification, cap activation at 2 hours, and expire eligibility after 6 months
- Prove the control with a before/after access test and a negative test with a non-member
- Send Entra audit logs to Log Analytics and detect activations with KQL

## Tools & Technologies

| Category | Tools |
|---|---|
| Identity platform | Microsoft Entra ID P2 (personal lab tenant) |
| Privileged access | Privileged Identity Management (PIM), role-assignable groups |
| Policy | Conditional Access, authentication contexts, authentication strengths |
| Role under test | Agent ID Administrator (Microsoft Entra built-in role) |
| Logging and detection | Entra diagnostic settings, Azure Log Analytics, KQL |

## Architecture

![Architecture: role-assignable group eligible for Agent ID Administrator, PIM activation calling authentication context c2, Conditional Access requiring MFA every time, and audit logs flowing to Log Analytics](screenshots/00-architecture.png)

> **Authentication context:** a label attached to a sensitive action. A Conditional Access policy targets the label instead of an app, and PIM asks Conditional Access what the label requires. All three parts have to be connected: the context, a policy that targets it, and the feature that uses it. A published context with no policy enforces nothing.

---

## What I Built

### 1. Negative-test user

I created **lab-outsider** (display name Lab Outsider) with no license and no roles. It's used later to prove that someone outside the group gets nothing.

**Entra ID → Users → New user:**

![Creating the lab-outsider test user](screenshots/01-create-lab-outsider-user.png)

### 2. Role-assignable group

**Entra ID → Groups → New group.** Security group **PIM-AgentID-Admins** with **Microsoft Entra roles can be assigned to the group** turned on. This flag can't be changed after the group is created.

![New security group with role assignment turned on](screenshots/02-new-role-assignable-group.png)

My admin account is the only member.

![Adding my admin account as the only member](screenshots/03-add-group-member.png)

### 3. Authentication context

**Conditional Access → Authentication contexts → New.** I created **PIM - Agent ID Administrator** with ID **c2** and published it to apps. (`c1` is already used by my Global Administrator activation in [Lab 3](../lab-03-pim-phishing-resistant-mfa/).)

![Authentication context c2 published to apps](screenshots/04-authentication-context.png)

### 4. Conditional Access policy

**"PIM - Agent ID Administrator - Require MFA"**

| Setting | Value |
|---|---|
| Users | Include **PIM-AgentID-Admins**, exclude the break glass account |
| Target resources | Authentication context **c2 - PIM - Agent ID Administrator** |
| Grant | Require authentication strength = **Multifactor authentication** |
| Session | Sign-in frequency = **Every time** |
| State | Report-only at first, then **On** |

Users: the group is included.

![Conditional Access users: PIM-AgentID-Admins included](screenshots/05-ca-policy-users.png)

Target resources: the authentication context, not an app.

![Conditional Access target resources: authentication context](screenshots/06-ca-policy-target-resources.png)

Grant: authentication strength set to **Multifactor authentication**.

![Grant control: require authentication strength, Multifactor authentication](screenshots/07-ca-policy-grant-mfa-strength.png)

Session: **Sign-in frequency → Every time**. I added this after the first test (see [Troubleshooting](#troubleshooting-what-went-wrong-and-how-i-found-it)).

![Session control: sign-in frequency every time, policy On](screenshots/08-ca-policy-session-every-time.png)

### 5. PIM role settings

**ID Governance → Privileged Identity Management → Microsoft Entra roles → Roles → Agent ID Administrator.**

![Agent ID Administrator in the PIM roles list](screenshots/09-pim-roles-agent-id-admin.png)

**Role settings → Edit → Activation tab:**

- Activation maximum duration: **2 hours**
- On activation, require: **Microsoft Entra Conditional Access authentication context → PIM - Agent ID Administrator**
- **Require justification on activation**

![PIM activation settings: 2 hours, authentication context, justification](screenshots/10-pim-activation-settings.png)

**Assignment tab:** permanent eligible assignment is turned off, and eligible assignments expire after **6 months**, so access has to be renewed.

![PIM assignment settings: no permanent eligible, expire after 6 months](screenshots/11-pim-assignment-settings.png)

### 6. Eligible assignment to the group

**Assignments → Add assignments.** Role **Agent ID Administrator**, member **PIM-AgentID-Admins**:

![Add assignment: group selected for Agent ID Administrator](screenshots/12-add-assignment-group.png)

Assignment type **Eligible**, ending 6 months out:

![Assignment type Eligible with a 6-month end date](screenshots/13-add-assignment-eligible.png)

### 7. Turn the policy On

After checking the settings in Report-only, I switched the policy to **On**.

![Conditional Access policy switched On](screenshots/14-ca-policy-on.png)

### 8. Logging to Log Analytics

In the Azure portal I created the workspace **law-bamco-lab** (East US) in its own resource group.

![Creating the Log Analytics workspace](screenshots/21-create-log-analytics-workspace.png)

![Workspace law-bamco-lab created](screenshots/22-log-analytics-workspace-list.png)

**Entra admin center → Monitoring & health → Diagnostic settings → Add diagnostic setting.** I named it **send-audit-logs-to-law**, checked **AuditLogs** and **SignInLogs**, and sent them to the workspace.

![Diagnostic setting sending AuditLogs and SignInLogs to the workspace](screenshots/23-diagnostic-setting-config.png)

![Diagnostic setting saved](screenshots/24-diagnostic-setting-saved.png)

> Saving a diagnostic setting needs Global Administrator or Security Administrator. GA is eligible only in this tenant, so I had to activate it through PIM (with phishing-resistant MFA from Lab 3), save the setting, and deactivate it.

---

## Validation

### 1. Before activation: no access

With nothing activated, **My roles → Active assignments** was empty:

![No active role assignments before activation](screenshots/15-before-no-active-roles.png)

**Agents → Agent lifecycle policies (Preview)** returned *"You do not have sufficient permissions to view or manage lifecycle policies."*

![Permission error on Agent lifecycle policies before activation](screenshots/16-before-permission-error.png)

### 2. Activate through PIM

Under **Eligible assignments**, Agent ID Administrator showed **Membership: Group**, so the access comes from the group, not a direct assignment. I activated it for 2 hours with a justification.

![Activating Agent ID Administrator with a justification](screenshots/17-activate-with-justification.png)

### 3. Fresh MFA on activation

After adding **Sign-in frequency: Every time**, I ran the activation again. The Activate pane showed a warning that a Conditional Access policy may require additional verification, which means PIM is calling authentication context `c2`.

![Activation pane warning that a Conditional Access policy requires additional verification](screenshots/17a-activate-ca-warning.png)

Clicking it sent me to a new sign-in with an **Authenticator number-matching prompt**, even though I was already signed in. The role can't be activated until this is approved.

![Microsoft Authenticator number-matching prompt during activation](screenshots/17b-mfa-number-match-prompt.png)

The role showed up under **Active assignments** with an end time:

![Agent ID Administrator active through the group, with an end time](screenshots/18-role-active-time-limited.png)

### 4. After activation: access works

The same lifecycle policies page now loaded and showed the default agent identity inactivity policy instead of the permission error.

![Agent lifecycle policies visible after activation](screenshots/19-after-lifecycle-policies-visible.png)

### 5. Negative test: a non-member gets nothing

Signed in as **lab-outsider**, **My roles → Eligible assignments** showed no results. Without group membership there's nothing to activate.

![lab-outsider has no eligible roles](screenshots/20-negative-test-lab-outsider.png)

### 6. Detection with KQL

**Log Analytics workspace → Logs (KQL mode):**

```kql
AuditLogs
| where TimeGenerated > ago(3h)
| where OperationName has "PIM"
| extend Actor = tostring(InitiatedBy.user.userPrincipalName)
| extend Target = tostring(TargetResources[0].displayName)
| project TimeGenerated, OperationName, Actor, Target, Result, ResultReason
| order by TimeGenerated desc
```

![KQL results showing PIM activation and deactivation events](screenshots/25-kql-pim-events.png)

| Time (UTC) | Operation | Result |
|---|---|---|
| 12/20/2026 11:58:31 PM | Remove member from role completed (PIM deactivate) | success |
| 12/21/2026 12:00:33 AM | Add member to role requested (PIM activation) | success |
| 12/21/2026 12:00:39 AM | Add member to role completed (PIM activation). Justification: "Lab test: generating audit event for KQL detection" | success |

The justification text shows up in `ResultReason`, so every activation can be tied to a reason. Audit events only reach the workspace from the moment the diagnostic setting is saved, so earlier activations aren't in Log Analytics.

---

## How It Maps to Zero Trust

| Zero Trust principle | How this lab applies it |
|---|---|
| **Verify explicitly** | Being signed in isn't enough. Every activation triggers a fresh MFA challenge because sign-in frequency is set to every time. |
| **Least privilege** | No standing access. The role is eligible only, active for at most 2 hours, and eligibility expires after 6 months. Access comes from group membership, so removing someone from the group removes the role. |
| **Assume breach** | Every activation, with its justification, lands in Log Analytics where it can be queried and alerted on. |

### Tiered design

Global Administrator activation ([Lab 3](../lab-03-pim-phishing-resistant-mfa/)) uses context `c1` with **phishing-resistant MFA**. Agent ID Administrator uses its own context `c2` with **standard MFA**. Because each role has its own context, stronger roles can require stronger authentication without affecting the others.

---

## Troubleshooting (What Went Wrong and How I Found It)

| Issue | Cause | Fix |
|---|---|---|
| Role missing from My roles after creating the group | A group alone grants nothing. The role has to be assigned to the group as eligible in PIM. | Created the eligible assignment and refreshed. The role appeared with Membership: Group. |
| No MFA prompt on the first activation | A passkey sign-in a few minutes earlier had already put an MFA claim in my session, and Conditional Access accepted it. | Added **Sign-in frequency: Every time** so each activation forces a new authentication. The next activation prompted for MFA (Validation step 3). |
| Diagnostic setting failed with `AuthorizationFailed` | No admin role was active. Global Administrator is eligible only. | Activated GA through PIM, saved the setting, and deactivated. This also confirmed there's no standing privilege. |
| Empty Agents pages couldn't prove access on their own | No agents exist in the tenant, so an empty list looks the same before and after. | Used the permission error, role assignment state, and audit events as evidence. |

---

## What I'll Try Next

- [ ] **Manage a live agent.** I proved access through the Agents pages, not by managing an actual agent identity. Next I want to deploy a test agent identity and manage it after activating the role, so the before/after test uses a real agent.
- [ ] **Require phishing-resistant MFA for this role.** Agent ID Administrator uses standard MFA. Every privileged role should require phishing-resistant MFA, so I'll switch the `c2` policy's authentication strength to match Global Administrator.
- [ ] **Alert on activations.** KQL finds the events, but nothing notifies anyone. A Log Analytics alert rule on PIM activations would finish the detection side.

---

## Cleanup

Capture all evidence first, then in this order:

1. Delete the Entra diagnostic setting (needs Global Administrator or Security Administrator through PIM) so Entra stops sending to the workspace.
2. Delete the Log Analytics workspace or its resource group. Check **Delete the workspace permanently** if the name will be reused.
3. Optionally remove the eligible assignment, then the Conditional Access policy, the authentication context, the group, and the test user, in that order.

## Skills Demonstrated

Microsoft Entra ID, Privileged Identity Management, role-assignable groups, Conditional Access (authentication contexts, authentication strengths, session controls), Microsoft Entra Agent ID, diagnostic settings, Azure Log Analytics, KQL, Zero Trust design, troubleshooting. Aligns with SC-300 topics.

---

> **Privacy note:** Tenant domains, user principal names, email addresses, account names, object and application IDs, and the signed-in account details were redacted. Raw log exports aren't included.

[← Back to IAM Labs](../../)
