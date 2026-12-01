# Lab 20 — Monitor and Maintain Microsoft Entra ID

## Overview

This is my twentieth SC-300 lab, and it's the last one in the series. I did it in my own Microsoft Entra tenant for the made-up company **Bam Co.**

The earlier labs were about setting things up. This one is about keeping an eye on it afterward: who signed in, what changed, how long the logs are kept, how to keep them longer, and how healthy the tenant's security looks overall.

I looked through the **sign-in logs** and **audit logs**, found the same logs inside Users, Groups, and Enterprise apps, checked an app's **Usage & insights**, opened the **diagnostic settings** used to export logs, and ended on the **Identity Secure Score**.

The big takeaway is that **logs only help if you can still get to them.** The portal keeps them for a short time, so anything you need for longer has to be exported somewhere else.

## Architecture

![Architecture: log sources, Monitoring & health in Entra, and ways to keep logs longer](screenshots/00-architecture.png)

## Objectives

- Know how long each type of log is kept for each license level
- Read and filter the sign-in logs and audit logs
- Find the same logs inside Users, Groups, and Enterprise apps
- Use an app's Usage & insights page to see why sign-ins failed
- Understand how to keep logs longer with diagnostic settings, and why that has a cost
- Understand what a Log Analytics workspace and KQL are for
- Read the Identity Secure Score and its recommendations

## Tools & Technologies

| Category | Tools |
|---|---|
| Identity platform | Microsoft Entra ID |
| Portals | Microsoft Entra admin center |
| Features | Sign-in logs, audit logs, diagnostic settings, Usage & insights, Log Analytics, Identity Secure Score |
| Licensing | Free, P1, and P2 behave differently for log retention |
| Course | Microsoft Learn: SC-300 Identity and Access Administrator |

---

## Task 1 — How Long Are Logs Kept?

Before using the logs, it helps to know how long they last. It depends on the license.

| Report | Free | P1 | P2 |
|---|---|---|---|
| Audit logs | 7 days | 30 days | 30 days |
| Sign-ins | 7 days | 30 days | 30 days |
| Multifactor authentication usage | 30 days | 30 days | 30 days |
| Microsoft Graph activity logs | N/A | Must be stored in a storage account | Must be stored in a storage account |

| Security signal | Free | P1 | P2 |
|---|---|---|---|
| Risky users | Unlimited | Unlimited | Unlimited |
| Risky sign-ins | 7 days | 30 days | 90 days |

![How long logs are available](screenshots/01-log-retention-by-license.png)

A few things to remember:

- Free tenants only get **7 days** of audit and sign-in logs. After that they're gone.
- P1 and P2 both get **30 days**.
- Risky user and risky sign-in data comes from **Identity Protection**. The full detail there needs **P2**. Free and P1 only show a limited view.
- The portal has **no setting to extend** the retention period. To keep logs longer you export them (see Task 3).

## Task 2 — Sign-in Logs and Audit Logs

The logs are under **Entra ID → Monitoring & health**.

### 2.1 Sign-in logs

**Sign-in logs** shows every sign-in. By default it only shows the last 24 hours, but the date range can go back as far as 30 days.

It has separate tabs for:

- **User sign-ins (interactive)**
- **User sign-ins (non-interactive)**
- **Service principal sign-ins**
- **Managed identity sign-ins**

You can add filters, like user principal name or IP address, to narrow down a big list.

![Sign-in logs](screenshots/02-sign-in-logs.png)

> The Request ID, user principal name, IP address, and User columns are blacked out because they identify real people and a real network. The Application, Status, and Resource columns are left visible. Status shows Success, one Failure, and one Interrupted sign-in.

### 2.2 Download the logs

The **Download** button saves the current view as **JSON** or **CSV**. That file can be fed into another tool for analysis.

![Download sign-in logs as JSON or CSV](screenshots/03-download-sign-in-logs.png)

### 2.3 Audit logs

**Audit logs** shows what people did inside Entra: changes that were requested, approved, or failed. It's usually the first place to look after an incident, because it shows the steps that led up to it.

You can filter by service, category, activity, and status. A good first filter is **Status = Failure**, so the problems come first.

![Audit logs with a failed role change highlighted](screenshots/07-audit-logs.png)

> The highlighted row is a failed attempt to add a member to a role in PIM. The status reason is **RoleAssignmentExists**, meaning the assignment was already there. The other rows are the PIM role and group changes from [Lab 19](../lab-19-privileged-identity-management/).

## Task 3 — Keeping Logs Longer

The retention period can't be changed in the portal, so there are two options:

1. **Download** the logs as JSON or CSV and analyze them somewhere else
2. **Export** them automatically with **diagnostic settings**

### 3.1 Export data settings

The **Export data settings** link, next to the Download button, opens the diagnostic settings page.

![Export data settings link](screenshots/04-export-data-settings.png)

### 3.2 Diagnostic settings

This page lists the diagnostic settings that have been created. In my tenant it says **No diagnostic settings defined**, and the **Add diagnostic setting** link starts a new one.

![Diagnostic settings list](screenshots/05-diagnostic-settings-list.png)

The page also lists every log type that can be exported, including audit logs, sign-in logs, non-interactive and service principal sign-ins, managed identity sign-ins, risky users, and network access logs.

### 3.3 Choose logs and destinations

A diagnostic setting has a **name**, the **logs** to collect, and one or more **destinations**:

| Destination | What it's for |
|---|---|
| **Log Analytics workspace** | Keep and query the logs for as long as needed. Used by Microsoft Sentinel and Defender for Cloud |
| **Storage account** | Cheap long-term archive |
| **Event hub** | Stream the logs on to other systems |
| **Partner solution** | Send them to an onboarded third-party tool |

![Diagnostic setting destinations](screenshots/06-diagnostic-setting-destinations.png)

> I only opened this page to look at the options and didn't save a diagnostic setting, so nothing is being exported from my tenant.

**Cost matters here.** Sending the same logs to a Log Analytics workspace *and* a storage account means paying twice, once for each place that stores them. Only export the log types you actually need.

## Task 4 — The Same Logs, Inside Other Features

You don't always have to go to Monitoring & health. Most features have their own **Audit logs** (and often **Sign-in logs**) under **Activity**, already filtered to that feature.

### Groups

Audit logs for group changes, like owners being added or removed and PIM activity on groups.

![Groups audit logs](screenshots/08-group-audit-logs.png)

### Users

Audit logs for user changes, covering the last month here, from services like Core Directory and Access Reviews.

![Users audit logs](screenshots/09-user-audit-logs.png)

### Enterprise applications

Audit logs for changes to applications, plus **Usage & insights** and **Sign-in logs** for the apps.

![Enterprise applications audit logs](screenshots/10-enterprise-app-audit-logs.png)

## Task 5 — Usage & Insights for an App

**Usage & insights** shows how an enterprise app is being used. I opened it for **Azure Portal**.

- **Sign-in activity** over the last 30 days: **39 successful** and **4 failed**
- **Sign-in failures** lists the error, the error code, how many times it happened, and when it was last seen

The failure was error **70046**: *the session has expired or is invalid due to re-authentication checks by Conditional Access.* It happened 4 times. It's a Conditional Access effect (see [Lab 9](../../2b-conditional-access/lab-09-conditional-access/)): the user's session was no longer valid and they were asked to sign in again.

![Usage and insights for Azure Portal](screenshots/11-app-usage-and-insights.png)

> This page also has a **Start a new access review** shortcut for inactive users, tying back to [Lab 18](../lab-18-access-reviews/).

## Task 6 — Log Analytics and KQL

A **Log Analytics workspace** is where Azure keeps logs from many services. Security tools like Microsoft Sentinel and Defender for Cloud read their data from it, so it's the usual home for logs you want to keep and search.

To query it you need **Kusto Query Language (KQL)**. The simplest query, `search *`, returns rows from every table.

![Log Analytics query](screenshots/12-log-analytics-kql.png)

> This screenshot is from the instructor's demo in the video, not from my tenant. I don't have a Log Analytics workspace connected to my Entra logs yet.

## Task 7 — Identity Secure Score

The **Identity Secure Score** rates the tenant's security setup as a percentage and lists recommendations to improve it. It refreshes every 24 hours and keeps a score history.

My tenant scored **58.05%**, with **12 security recommendations** and 1 best-practice recommendation.

![Identity Secure Score](screenshots/13-identity-secure-score.png)

Some of the recommendations in my list:

| Priority | Recommendation | Points | Status |
|---|---|---|---|
| High | Protect all users with a user risk policy | 0/7 | Active |
| High | Protect all users with a sign-in risk policy | 6.56/7 | Active |
| Medium | Protect your tenant with an Insider Risk condition in Conditional Access | 0/5 | Active |
| Low | Enable self-service password reset | 0.13/1 | Active |
| Low | Designate more than one global admin | 0/1 | Active |
| Low | Use least privileged administrative roles | 1/1 | Completed |
| Medium | Enable password hash sync if hybrid | 5/5 | Completed |

Each recommendation explains what it is, the steps to complete it, and the impact on users. If a recommendation doesn't fit, it can be **dismissed** or **postponed**.

Several of these match earlier labs: risk policies ([Lab 10](../../2c-identity-protection/lab-10-id-protection/)), self-service password reset ([Lab 7](../../2a-authentication/lab-07-self-service-password-reset/)), and password hash sync ([Lab 4](../../1-identities/lab-04-hybrid-identity/)).

---

## What I Learned

- Free tenants keep audit and sign-in logs for 7 days, and P1 and P2 keep them for 30 days
- Risky sign-in detail needs P2, and risky sign-ins are kept for 90 days there
- The portal can't extend retention, so longer retention means downloading or exporting the logs
- Diagnostic settings can send logs to a Log Analytics workspace, a storage account, an event hub, or a partner solution, and each destination costs money
- The audit logs are the first stop after an incident, and filtering by Failure surfaces problems quickly
- Users, Groups, and Enterprise apps each have their own audit logs, so I don't always need Monitoring & health
- Usage & insights shows why an app's sign-ins fail, like the Conditional Access re-authentication error 70046
- Log Analytics is queried with KQL and is what Sentinel and Defender for Cloud use behind the scenes
- The Identity Secure Score turns best practices into a to-do list with points

---

> **Note:** Screenshots are from my personal lab tenant. My admin account, the user columns in the sign-in logs, and the IP and request ID columns have been redacted. The Log Analytics screenshot comes from the video's demo tenant. Bam Co. is a made-up company.

[← Back to Entra ID Labs](../../)
