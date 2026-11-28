# Skyline CRM: Run in VS Code

## 1. Open the project

Open VS Code and open this folder:

```text
C:\Users\anike\Documents\ChatGPT\FINAL
```

Open the VS Code terminal with **Terminal > New Terminal**.

## 2. Go to the project folder

Run:

```powershell
cd C:\Users\anike\Documents\ChatGPT\FINAL
```

## 3. Configure MySQL password

The commands below must be run in **PowerShell**, not Command Prompt. If your
prompt starts with `C:\Users\anike>` and `Start-Service` is not recognized,
type `powershell` first or open PowerShell from the Start menu.

When `run.ps1` starts, it asks for the MySQL root password if you have not set
`CRM_DB_PASSWORD` in the current PowerShell session. Enter your actual MySQL
password at that secure prompt; it will not be echoed in the terminal.

## 4. Check MySQL

```powershell
Get-Service MySQL80
```

The service must be running. The launcher uses port 3307 by default; set
`CRM_DB_URL` explicitly if your MySQL server uses another port.

## 5. First-time database setup

Run the schema once:

```powershell
Get-Content .\database\mysql_schema.sql |
& "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -h 127.0.0.1 -P 3307 -u root -p
 
```

Enter your MySQL password when prompted.

Apply the role migration:

```powershell
Get-Content .\database\role_migration.sql |
& "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -h 127.0.0.1 -P 3307 -u root -p
```

Add Booking and Sales IDs:

```powershell
Get-Content .\database\business_crud_migration.sql |
& "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -h 127.0.0.1 -P 3307 -u root -p
```

## 6. Start the project

Run:

```powershell
.\scripts\run.ps1
```

Keep this terminal open. The project starts:

```text
Frontend: http://localhost:5500
Backend:  http://localhost:8080/api
Database: MySQL skyline_crm at localhost:3307
```

## 8. Open the CRM

Open this address in Chrome:

```text
http://localhost:5500
```

## 9. Check the backend connection

Open a second VS Code terminal and run:

```powershell
Invoke-RestMethod http://localhost:8080/api/health
```

The `db` value should start with:

```text
jdbc:mysql://localhost:3307/skyline_crm
```

To inspect this same database in MySQL Workbench, use host `127.0.0.1` and port
`3307`. This computer also has an older MySQL 5.5 service on port `3306`; a
Workbench connection using `3306` is a different server. The MySQL command-line
client also defaults to port `3306` if `-P 3307` is omitted. Connect to the CRM
database explicitly with:

```powershell
& "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -h 127.0.0.1 -P 3307 -u root -p skyline_crm
```

Then confirm the session is on the expected server:

```sql
SELECT @@port, DATABASE();
```

The result should show port `3307` and database `skyline_crm`.

The **Create Agent** form adds a directory entry to the `agents` table. To
create an agent login account in `registeredusers` as well, use **Create User**
and choose the `AGENT` role.

## 10. Test accounts

```text
Admin Owner: admin@skyline.local / admin123
Employee:    employee@skyline.local / employee123
Agent:       agent@skyline.local / agent123
```

## 11. Stop the project

Return to the terminal running `run.ps1` and press:

```text
Ctrl + C
```

## 12. Fix a port-in-use error

If port `8080` or `5500` is already in use, run:

```powershell
Get-NetTCPConnection -LocalPort 8080,5500 -State Listen -ErrorAction SilentlyContinue |
ForEach-Object { Stop-Process -Id $_.OwningProcess -Force }
```

Then start again:

```powershell
.\scripts\run.ps1
```

## 13. Check backend errors

If the backend stops, run:

```powershell
Get-Content .\api.err.log -Tail 50
Get-Content .\api.log -Tail 50
```
