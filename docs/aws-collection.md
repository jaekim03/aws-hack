# Collecting from a real AWS account

`python scripts/collect_aws.py` reads users, groups, roles, managed, inline and trust policies.
It needs read-only access: `iam:List*` for users, groups, roles, policies and their attachments, plus `iam:GetPolicy`, `iam:GetPolicyVersion`, `iam:GetUserPolicy`, `iam:GetGroupPolicy` and `iam:GetRolePolicy`.
