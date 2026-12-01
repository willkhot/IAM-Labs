# Lab 18 — Access Reviews in Microsoft Entra ID

## Overview

This is my eighteenth SC-300 lab. I did it in my own Microsoft Entra tenant for the made-up company **Bam Co.**

In [Lab 17](../lab-17-entitlement-management/) I added access reviews to an access package. This lab covers access reviews on their own: a regular checkup on who has access to a group or app, so that access that's no longer needed gets removed.

I created a review of the **SOC** group where each member's **manager** decides whether they still need access, with a fallback reviewer, a quarterly schedule, and settings for what happens when a reviewer doesn't respond.

The big takeaway is that access reviews fight **stale access**. People change roles, projects end, and outside collaborators finish their work, but their access sticks around unless someone checks.

## Architecture

![Architecture: planning a review, the SOC group access review, and its outcome](screenshots/00-architecture.png)

## Objectives

- Understand what access reviews are and when they're useful
- Plan a review: what, who, how often, and who decides
- Create an access review for a group
- Choose reviewers, a fallback reviewer, and a recurrence
- Understand the completion settings, decision helpers, and notifications

## Tools & Technologies

| Category | Tools |
|---|---|
| Identity platform | Microsoft Entra ID |
| Portals | Microsoft Entra admin center |
| Features | Identity Governance, access reviews, reviewer decision helpers, recurrence, auto-apply results |
| Licensing | Microsoft Entra ID Governance (access reviews are part of it) |
| Course | Microsoft Learn: SC-300 Identity and Access Administrator |

---

## Task 1 — What Access Reviews Are

Access reviews let you **regularly review and confirm permissions**, so the right people have the right access to the right resources, no more and no less.

- They reduce risk by protecting, monitoring, and auditing access to critical assets, while keeping employees and business partners productive
- They're done in **Microsoft Entra ID Governance**

They're best for:
- Employees who **move** to a new role
- **Projects ending**
- **External users** who no longer need access

## Task 2 — Planning a Review

Before creating one, decide four things:

1. **What** resources will be checked
2. **Whose** access needs to be checked
3. **How often** it should happen
4. **Who** is responsible for the decisions

Reviewers can be resource owners, delegates, managers, specific people, or the users themselves (self-attestation). Reviewers are notified by email, and you can add a custom message to clarify what's expected. A review can also be piloted with a smaller group before rolling it out wider.

```text
 Plan ─► Create the review ─► Reviewers are notified ─► Reviewers decide ─► Results are applied ─► Repeats
 what,   scope, reviewers,    email and reminders        keep or remove       automatically or       on the
 who,    schedule                                                             manually               schedule
 how often, who decides
```

---

## Task 3 — Creating an Access Review

### 3.1 Getting started

**Identity Governance → Access reviews → New access review.** No reviews exist in my tenant yet.

![Access reviews, New access review](screenshots/01-access-reviews-new.png)

### 3.2 Choosing a template

There are two templates:

| Template | What it's for |
|---|---|
| Resource review | Review access to **one resource type**, like groups, teams, applications, access packages, Entra roles, or Azure roles |
| Catalog review | Review user access across **multiple resource types** in a catalog, including Entra ID and Azure resources |

I chose **Resource review** (**Select**).

![Access review templates](screenshots/02-access-review-template.png)

### 3.3 Review type and scope

I picked what to review and who to include:

| Setting | What I chose |
|---|---|
| Select what to review | **Teams + Groups** (applications are the other option) |
| Review scope | **Select Teams + groups**, and I picked the **SOC** group |
| Scope | **All users**. The other option is **Guest users only** |
| Inactive users only | Left off |

![Review type and scope](screenshots/03-review-type-and-scope.png)

> **Inactive users only** is useful for finding people who haven't been active in the last 30 days. They may no longer work at the company, so they likely no longer need access to their resources.

### 3.4 Reviewers

**Multi-stage review** adds more than one round of review, but I left it as a single stage.

| Reviewer option | What it does |
|---|---|
| Group owners | The owner of the group decides |
| Selected users or groups | A person or group I pick decides |
| Users review their own access | Users **self-attest** that they still need access, or give it up |
| Managers of users | Each user's manager decides. This only works if managers are filled in on user profiles |

I chose **Managers of users**, plus a **fallback reviewer** in case a manager isn't available.

### 3.5 Recurrence

| Setting | What I chose |
|---|---|
| Duration (in days) | 30 |
| Review recurrence | **Quarterly**. Weekly and monthly aren't offered because they'd overlap with a 30-day duration |
| Start date | 12/1/2026. It can be any date in the future |
| End | **Never**. It can also end on a specific date or after a set number of occurrences |

![Reviewers and recurrence](screenshots/04-reviewers-and-recurrence.png)

> A review shouldn't be a one-off unless there's a specific need. Running it on a **recurring** basis keeps stale users out of groups and apps.

### 3.6 Completion settings

| Setting | What I chose |
|---|---|
| Auto apply results to resource | On. The system automatically applies the outcome |
| If reviewers don't respond | **Take recommendations** |
| At end of review, send notification to | Myself |
| Enable reviewer decision helpers | **No sign-in within 30 days** is on. **User-to-Group Affiliation** is off |
| Justification required | On |
| Email notifications | On |
| Reminders | On, so reviewers who haven't responded get nudged |

![Completion settings](screenshots/05-completion-settings.png)

> The portal warns that auto-apply combined with "Remove access" or "Take recommendations" when reviewers don't respond could cause users to **lose all access** to the resource if the reviewers never respond. Only use that combination if you're okay with that.

### 3.7 Name, review, and create

I named it **SOC SG Review** with the description "For the group membership." The summary shows one group selected, everyone in scope, managers as reviewers, quarterly with no end, auto-apply enabled, and "Take recommendations" if reviewers don't respond.

![Name the review and create](screenshots/06-name-review-create.png)

> I didn't confirm the review in the Access reviews list afterward, so the screenshots only show the settings.

---

## Other Places to Create Access Reviews

Reviews for groups, teams, and applications are created here under **Access reviews**. Other types are set up in other places:

- **Access packages:** as part of entitlement management (see [Lab 17](../lab-17-entitlement-management/))
- **Privileged roles:** access reviews for Privileged Identity Management, like the one covered in [Lab 19](../lab-19-privileged-identity-management/)

---

## What I Learned

- Access reviews are a regular checkup that removes access people no longer need
- They're most useful when someone changes roles, a project ends, or an outside collaborator is done
- Planning matters: what to review, whose access, how often, and who decides
- Reviewers can be group owners, specific people, managers, or the users themselves
- A fallback reviewer covers the case where the main reviewer isn't available
- Recurring reviews keep access from going stale, and the schedule options depend on the review duration
- Auto-apply with "Take recommendations" can remove access if reviewers never respond, so it needs care
- Decision helpers, like "no sign-in within 30 days," help reviewers make good decisions

---

> **Note:** Screenshots are from my personal lab tenant. My admin account and my name where it shows as the fallback reviewer and the notification recipient have been redacted. Bam Co. is a made-up company.

[← Back to Entra ID Labs](../../)
