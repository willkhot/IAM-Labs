# 🔐 IAM Labs

Identity and Access Management labs on **Microsoft Entra ID**, built on my own from what I learned studying for **SC-300**.

## Related

The labs build on what I learned in my [SC-300 Exercises](https://github.com/willkhot/SC300-Exercises), the follow-along exercises from my SC-300 study.

## [Labs](labs/)

Labs I build on my own from what I learned in the course exercises.

### Implement and manage hybrid identity

| # | Lab | Topics |
|---|---|---|
| 01 | [Building a Hybrid Identity Lab: Active Directory on Hyper-V (Part 1)](labs/hybrid-identity/lab-01-hybrid-identity-ad-entra-connect/) | Hyper-V, Windows Server 2022, AD DS, DNS, new forest, domain join |
| 02 | [Building a Hybrid Identity Lab: Entra Connect Sync with Password Hash Sync (Part 2)](labs/hybrid-identity/lab-02-entra-connect-sync-phs/) | Entra Connect Sync, password hash sync, OU filtering, UPN suffixes, source anchor, Seamless SSO, password and group writeback |

### Plan and automate identity governance: privileged access

| # | Lab | Topics |
|---|---|---|
| 03 | [Zero Trust Privileged Access: Entra PIM + Phishing-Resistant MFA](labs/privileged-access/lab-03-pim-phishing-resistant-mfa/) | PIM just-in-time Global Admin, authentication context, Conditional Access, authentication strength, device-bound passkey, break glass, log validation |
| 04 | [Just-in-Time Access for AI Agent Administration: Agent ID Administrator with PIM + MFA](labs/privileged-access/lab-04-agent-id-admin-pim-mfa/) | Agent ID Administrator, role-assignable groups, eligible group assignment, authentication context, Conditional Access sign-in frequency, negative testing, diagnostic settings, Log Analytics, KQL |

> For IAM on AWS, see [Introduction to AWS IAM](https://github.com/willkhot/Cloud-Labs/tree/main/aws/lab-01-intro-to-iam) in my Cloud Labs.

## Author

**Will Khotsyphom**

[![GitHub](https://img.shields.io/badge/GitHub-willkhot-181717?logo=github)](https://github.com/willkhot)

## Security Note

Screenshots in this repository are sanitized. Tenant domains and IDs, user principal names, object IDs, emails, account names, device names and IP addresses are redacted or replaced with placeholders. The users and company shown (Bam Co.) are fictional test accounts in a personal lab tenant.
