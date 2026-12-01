# Risk Identification Checklist — University Database

| # | Asset | Threat | Vulnerability | Likelihood | Impact | Risk Rating | Mitigation |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | Student Records (students) | Unauthorized Access | Weak Passwords | High | High | Critical | Strong Password Policy & MFA |
| 2 | User Login Table (users) | SQL Injection Attack | Unsanitized User Inputs | High | High | Critical | Stored Procedures & Parameterized Queries |
| 3 | Student Grades (grades) | Privilege Escalation / Tampering | Excessive User Permissions | Medium | High | High | RBAC & ABAC (Least Privilege) |
| 4 | National ID / FIN & Passwords | Data Theft / Disk Exposure | Plaintext Storage | Medium | High | High | TDE & Column-Level Encryption |
| 5 | Course & Enrollment Data | Accidental Data Corruption | Missing Integrity Constraints | Low | Medium | Medium | Primary, Foreign Key & Check Constraints |