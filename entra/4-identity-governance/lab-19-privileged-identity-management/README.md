# Lab 19 — Privileged Identity Management (PIM) in Microsoft Entra ID

## Overview

This is my nineteenth SC-300 lab. I did it in my own Microsoft Entra tenant for the made-up company **Bam Co.**

**Privileged Identity Management (PIM)** makes powerful access **eligible** instead of permanent. A user who needs an admin role doesn't hold it all day. They activate it when they have a task, for a limited time, and it goes away on its own. That's **just-in-time (JIT)** and **just-enough access (JEA)**, which is least privilege from Zero Trust.

I used PIM in three places:
- **Entra roles:** made my test user eligible for **Application Administrator**, tuned the role settings, and activated the role as that user
- **Groups:** made the same user eligible to be an **owner** of the **SOC** group
- **Azure resources:** made the user eligible for **Virtual Machine Administrator Login** on my subscription

I also looked at PIM alerts, access reviews on roles, and the audit history. My [Zero Trust PIM lab](../../../labs/privileged-access/lab-03-pim-phishing-resistant-mfa/) uses PIM on my own admin account, and this lab walks through the PIM features from the course.

## Architecture

![Architecture: admin assigns eligible roles in PIM for Entra roles, groups, and Azure resources; the user activates them for a limited time; alerts, reviews, and audit history monitor it](screenshots/00-architecture.png)

## Objectives

- Understand just-in-time and just-enough access
- Make a user eligible for an Entra role instead of permanently assigning it
- Configure role settings: activation length, MFA, justification, approval, and notifications
- Activate an eligible role as the user and see it expire
- Use PIM for groups and for Azure resource roles
- Review PIM alerts, access reviews on roles, and the audit history

## Tools & Technologies

| Category | Tools |
|---|---|
| Identity platform | Microsoft Entra ID |
| Portals | Microsoft Entra admin center |
| Features | Privileged Identity Management, eligible vs active assignments, role settings, activation, alerts, access reviews, PIM for Groups, PIM for Azure resources, audit history |
| Licensing | Microsoft Entra ID P2 or Microsoft Entra ID Governance |
| Course | Microsoft Learn: SC-300 Identity and Access Administrator |

---

## Task 1 — How PIM Works

```text
                       ELIGIBLE                            ACTIVE                      BACK TO NORMAL
              ┌──────────────────────┐   activate   ┌──────────────────────┐   time   ┌──────────────────┐
  Admin  ───► │ Assigned as eligible │ ───────────► │ Role is active for a │ ───────► │ Role expires on  │
  assigns     │ (holds no access)    │   MFA +      │ limited time (e.g.   │   ends   │ its own, or user │
              └──────────────────────┘   reason     │ 30 min to 2 hours)   │          │ deactivates early│
                         ▲                           └──────────┬───────────┘          └────────┬─────────┘
                         │                                      │                               │
                         │                       Notification + audit log entry                 │
                         └────────────  user can request the role again whenever needed  ◄──────┘
```

| Term | What it means |
|---|---|
| Eligible | The user **can** become the role, but doesn't have it right now. Nothing to abuse if their account is compromised |
| Active | The user holds the role right now. Either they activated it, or an admin assigned it directly |
| Activation | The step where an eligible user takes the role, usually with MFA and a reason |

Anyone with an admin role could do harm with a stolen account. With PIM, the attacker would first have to find an eligible role, then get past MFA and any other controls before the role could be used.

**PIM can manage three things**, which my notes call out on the quick start page:

![PIM quick start, Entra roles, Groups, and Azure resources](screenshots/01-pim-quick-start.png)

---

## Task 2 — Assigning an Eligible Entra Role

**PIM → Microsoft Entra roles.** The Quick start page has **Assign eligibility** (or go to **Roles → Add assignments**).

![PIM Entra roles quick start, Assign eligibility](screenshots/02-pim-entra-roles.png)

The Roles list shows every Entra role, with the number of **Active** and **Eligible** members for each. **Add assignments** starts the process.

![PIM Roles, Add assignments](screenshots/03-pim-roles-add-assignments.png)

I picked the **Application Administrator** role, left the scope as **Directory** (the whole tenant), and selected my test user, **Kaitlyn Ly**. The scope could also be a single app or service principal.

![Add assignments, role and member](screenshots/04-add-assignment-role-and-member.png)

On the **Setting** tab, the **Assignment type** is **Eligible** (the other choice is **Active**), and I left **Permanently eligible** checked.

![Assignment type, Eligible](screenshots/05-assignment-type-eligible.png)

> Up to this point, I could have done the same thing under **Roles & admins** in Entra. The difference is the **Eligible** choice. Kaitlyn can request the role when she needs it, instead of holding it all the time.

Back on the role's **Assignments** page, Kaitlyn shows under **Eligible assignments** with an end time of **Permanent**.

![Eligible assignment listed](screenshots/06-eligible-assignment-listed.png)

---

## Task 3 — Role Settings

**Role → Settings** controls how a role behaves for **everyone** who has it. That's the key point: a change here applies to every user of the role, not just one person.

### 3.1 Activation

| Setting | What it does |
|---|---|
| Activation maximum duration | How long the role stays active, from 30 minutes to 24 hours. This is the **JIT** part. Mine is set to **2 hours** |
| On activation, require | **None**, **Azure MFA**, or a Conditional Access **authentication context**. Mine is **Azure MFA**, so a stolen password isn't enough to claim the role |
| Require justification on activation | On. The user has to give a reason |
| Require ticket information | Off |
| Require approval to activate | Off |

![Role settings, Activation](screenshots/07-role-settings-activation.png)

> Approval is a good control for the most sensitive roles. But if an admin needs the role many times a day, waiting on someone to approve every time hurts productivity. MFA plus a reason is a lighter option that still stops a stolen account.

### 3.2 Assignment

| Setting | What I saw |
|---|---|
| Allow permanent eligible assignment | On. Otherwise the eligibility expires after a set time (**1 year** at most) |
| Allow permanent active assignment | On, and active assignments expire after **6 months** by default |
| Require Azure MFA on active assignment | Off |
| Require justification on active assignment | On |

![Role settings, Assignment](screenshots/08-role-settings-assignment.png)

### 3.3 Notification

PIM can email people when roles are assigned or activated. By default, **Admin**, **Assignee**, and **Approver** are checked for each event. A security team could use the activation alert to notice if someone elevates when they shouldn't have.

![Role settings, Notification](screenshots/09-role-settings-notification.png)

> I left the default settings in place for this lab.

---

## Task 4 — Activating the Role as the User

As **Kaitlyn**, I opened **PIM → My roles**. **Application Administrator** is under **Eligible assignments**, and there are no active roles from PIM yet. I clicked **Activate**.

![My roles, eligible assignment](screenshots/10-my-roles-eligible.png)

The activation panel has:

- **Custom activation start time:** for a delayed start. Left unchecked, so it starts now
- **Duration:** I set **0.5 hours**, a shorter time than the 2-hour maximum, since the task was quick
- **Reason:** "Updating registered HR app."

![Activate Application Administrator](screenshots/11-activate-role.png)

After a few seconds, the role shows on the **Active assignments** tab as **Activated**, with an end time. The user can **Deactivate** it early, or activate it again if they need more time.

![Role activated](screenshots/12-role-activated.png)

> The **User Administrator** row above it is a separate permanent assignment (**Assigned**). It's what a standing role looks like compared to an activated one that expires.

---

## Task 5 — Alerts and Access Reviews

### 5.1 Alerts

**PIM → Alerts** shows security warnings about how roles are being used. No alerts are active in my tenant.

![PIM Alerts](screenshots/13-alerts.png)

**Alerts → Setting** lists what PIM watches for, such as:
- Roles that don't require MFA for activation
- Eligible administrators who aren't activating their role
- Roles being assigned outside of PIM
- Roles being activated too frequently
- Too many global administrators
- Potential stale accounts in a privileged role

I opened **There are too many global administrators** and set the thresholds to a minimum of **3** Global Administrators and **10%** of all administrators.

![Alert settings, too many global administrators](screenshots/14-alert-settings.png)

> Microsoft recommends having **no more than five** Global Administrators in a tenant. Alerts like "stale accounts" can also show a **Fix** option to remove the unused role.

### 5.2 Access reviews on roles

**PIM → Access reviews** is where reviews of Entra roles are created. None exist yet. This matches the idea from [Lab 18](../lab-18-access-reviews/): people shouldn't hold roles "just in case." Reviews find stale assignments so they can be removed.

![PIM Access reviews](screenshots/15-access-reviews-on-roles.png)

---

## Task 6 — PIM for Groups

PIM can also manage **group** membership and ownership. That's useful when a group has a role, a license, or app access attached to it, because a user can be **eligible** for the group instead of always being in it.

**PIM → Groups** lists security groups. I selected **SOC**.

![PIM Groups](screenshots/16-pim-groups.png)

> Not every group appears at first. Groups have to be **onboarded** to PIM, using **Discover groups** at the top of the page. And **dynamic groups can't be used**, because membership comes from a rule, so a user can't request it. Only **assigned** groups work.

I added an assignment on SOC: the **Owner** role for Kaitlyn.

![Add assignments, SOC owner](screenshots/17-group-add-assignment-owner.png)

I kept the assignment type as **Eligible**. The maximum for eligibility is 1 year, so the dates run from 12/1/2026 to 12/1/2027.

![Eligible group assignment](screenshots/18-group-assignment-eligible.png)

The group's **Owner** page now lists Kaitlyn as eligible.

![Group owner, eligible assignment](screenshots/19-group-owner-eligible-listed.png)

As **Kaitlyn**, **My roles → Groups** shows the eligible **Owner** assignment for SOC.

![My roles, Groups](screenshots/20-my-roles-groups-eligible.png)

Activating it works the same way: choose the time (0.5 hours) and give a reason, "Reorganizing group memberships."

![Activate group Owner](screenshots/21-activate-group-owner.png)

> I didn't capture the result of this activation.

---

## Task 7 — PIM for Azure Resources

PIM also manages **Azure RBAC roles**, so someone can be eligible for a role on a subscription or resource instead of holding it permanently. For the basics of Azure roles and scope, see [Lab 12](../../2d-azure-resource-access/lab-12-azure-roles-managed-identities/).

**PIM → Azure resources.** I chose the subscription as the scope and clicked **Manage resource**.

![Azure resources, select subscription](screenshots/22-azure-resources-scope.png)

The subscription's overview shows how many members hold which roles, and how many are eligible vs permanently active. **Roles** is where assignments are managed.

![Azure resources overview](screenshots/23-azure-resources-overview.png)

I added the **Virtual Machine Administrator Login** role for Kaitlyn. This role lets a user sign in to a VM as an admin using their Entra account instead of a local VM username and password.

![Add assignments, VM Administrator Login](screenshots/24-azure-add-assignment-vm-role.png)

![Eligible, 1 year maximum](screenshots/25-azure-assignment-eligible.png)

As **Kaitlyn**, the role shows under **My roles → Azure resources** as eligible, with an **Activate** link.

![My roles, Azure resources](screenshots/26-my-roles-azure-eligible.png)

The activation panel asks for a duration and a reason ("Log in to test VM."). The red arrow marks the **Activate** button. I didn't capture the result.

![Activate VM Administrator Login](screenshots/27-activate-azure-role.png)

> Signing in is **authentication**, and what the user can do after that is **authorization**. Entra handles the sign-in, but without the right RBAC role, the user couldn't do anything on the VM. That's why they'd activate this role first.

---

## Task 8 — Auditing

**PIM → My audit history** (and **Resource audit** for Azure resources) shows who changed what in PIM and when. My history shows the alert setting update, the role setting update, and Kaitlyn's eligible assignment being requested and completed. The two Global Administrator rows are PIM activations from my own admin account.

![PIM audit history](screenshots/28-audit-history.png)

> Audit history is useful for investigations. If something goes wrong, you can see who elevated, to what role, when, and why.

---

## What I Learned

- PIM turns permanent admin access into **eligible** access that users activate for a limited time, which is just-in-time and just-enough access
- Eligible users hold no access until they activate, so a stolen account has less to abuse
- Role settings (activation length, MFA, justification, approval, notifications) apply to **everyone** with the role, so changes need care
- Requiring MFA and a reason on activation is a lighter control than approval, which can slow down people who need a role often
- Eligibility can last up to a year at most, and then it has to be assigned again
- PIM also covers **groups** (assigned groups only, not dynamic ones) and **Azure resource roles**
- Alerts, access reviews on roles, and the audit history help find stale roles and track who elevated

---

> **Note:** Screenshots are from my personal lab tenant. My admin account, the test user's sign-in name, my name in the audit history, the group object IDs, and the subscription ID have been redacted. Kaitlyn Ly is a fictional test account, and Bam Co. is a made-up company.

[← Back to Entra ID Labs](../../)
