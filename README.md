<!-- project-1-starter-readme: delete this line when you replace this file with your own README -->
# Project 1: the Voting App on three AWS servers

This is the repository of Project 1 of the Ironhack DevOps and Cloud Engineering bootcamp. **Fork it and work in your fork.** The brief, with everything you must build, is in the course.

## What is here

| Path | What it is |
|------|------------|
| `vote/`, `worker/`, `result/` | The application: five services in three languages (Redis and PostgreSQL are the other two). **You may not change this code.** You configure it from the outside |
| `terraform/` | Your infrastructure. `providers.tf`, `variables.tf` are given because the checker relies on them. The other files are yours |
| `deploy.sh` | Your deployment script. It has a short contract and nothing else |
| `systemd/` | Your unit files, one per service |
| `verify.sh` | The checker: your repository, your real AWS account and a real vote on your live app (about 35 checks) |
| `SUBMISSION.md` | The questions you hand in |
| `teardown.sh`, `verify-teardown.sh` | Destroy everything and prove nothing is left |
| `CHECKLIST.md` | Your plan for the week |
| `.lab/` | The checker and your handle. **Do not delete or edit it** |

## Your own README

When you write the project's README (how to provision, deploy and reach the private servers, plus your diagram), **replace this file** and delete the first line. The checker knows the difference.
