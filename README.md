# Advanced Shell Scripting: Linux System Health Monitoring

## Project Overview

This project implements a Linux system health monitoring solution using Bash scripting on an Ubuntu Server virtual machine.

The purpose of the project is to monitor important system resources, generate health reports, log monitoring results, and send email alerts when disk usage exceeds a specified threshold.

## Technologies Used

- Ubuntu Server
- Bash Shell Scripting
- Linux Command-Line Tools
- Cron Jobs
- Postfix Mail Server
- Gmail SMTP
- Mailutils

## Project Features

### 1. CPU Monitoring
- Displays CPU usage information.
- Identifies the top five CPU-consuming processes.

### 2. Memory Monitoring
- Displays total memory.
- Shows used and available memory.

### 3. Disk Usage Monitoring
- Checks filesystem disk usage.
- Monitors the root filesystem (`/`).
- Uses a 90% disk usage alert threshold.

### 4. Email Notifications
- Sends email notifications through Gmail SMTP.
- Uses Postfix as the mail transfer agent.
- Sends an alert when disk usage reaches or exceeds 90%.

### 5. Automated Monitoring with Cron
- Runs the system health check script every hour.
- Runs the disk monitoring script every 10 minutes.
- Automatically checks system resources without manual intervention.

### 6. Alert State Management
- Uses a state file to prevent repeated disk alerts.
- Sends an alert when disk usage first reaches the threshold.
- Resets the alert state when disk usage drops below the threshold.

## Project Files

| File | Description |
|---|---|
| `health_check.sh` | Main system health monitoring script |
| `health_check.log` | Stores health monitoring reports |
| `/usr/local/bin/disk_monitor.sh` | Disk usage monitoring and alert script |
| `/var/tmp/disk_alert_state` | Tracks whether a disk alert has already been sent |

## Installation and Configuration

### Step 1: Update Ubuntu

```bash
sudo apt update && sudo apt upgrade -y
```

### Step 2: Install Required Packages

```bash
sudo apt install mailutils postfix -y
```

### Step 3: Make the Health Check Script Executable

```bash
chmod +x ~/health_check.sh
```

### Step 4: Run the Health Check Script

```bash
./health_check.sh
```

![Screenshot-1](Screenshot-1.png)

### Step 5: Configure Disk Monitoring

Create the disk monitoring script:

```bash
sudo nano /usr/local/bin/disk_monitor.sh
```

Add the following code:

```bash
#!/bin/bash

THRESHOLD=90
STATE_FILE="/var/tmp/disk_alert_state"

CURRENT_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

if [ "$CURRENT_USAGE" -ge "$THRESHOLD" ]; then
    if [ ! -f "$STATE_FILE" ]; then
        echo "alerted" > "$STATE_FILE"

        echo "WARNING: Root disk usage is ${CURRENT_USAGE}%, above the ${THRESHOLD}% threshold." \
        | mail -s "Disk Usage Alert" ishaqsalimon@gmail.com
    fi
else
    rm -f "$STATE_FILE"
fi
```

Make the script executable:

```bash
sudo chmod +x /usr/local/bin/disk_monitor.sh
```

### Step 6: Configure Cron Jobs

Edit the current user's crontab:

```bash
crontab -e
```

Add:

```bash
0 * * * * /home/vagrant/health_check.sh >> /home/vagrant/health_check.log 2>&1
```

Edit the root crontab:

```bash
sudo crontab -e
```

Add:

```bash
*/10 * * * * /usr/local/bin/disk_monitor.sh
```

Verify the scheduled jobs:

```bash
crontab -l
sudo crontab -l
```

![Screenshot-2](Screenshot-2.png)

### Step 7: Verify Cron Service

```bash
sudo systemctl status cron
```

Ensure the service is active and running.

## Email Configuration

Postfix was configured to use Gmail SMTP as an external mail relay.

Configuration includes:

- Gmail SMTP server: `smtp.gmail.com`
- Port: `587`
- STARTTLS encryption
- SASL authentication
- Gmail App Password authentication

**Security:** Never upload Gmail App Passwords or other credentials to GitHub. Keep credentials protected and restrict access to configuration files.

## Testing and Verification

### Test the Health Check Script

```bash
./health_check.sh
```

### Check the Health Monitoring Log

```bash
cat ~/health_check.log
```

![Screenshot-3](Screenshot-3.png)

### Test Email Delivery

```bash
echo "Ubuntu monitoring test successful" | mail -s "Health Check Test" your-email@gmail.com
```

### Check Postfix Mail Logs

```bash
sudo tail -n 20 /var/log/mail.log
```

Successful delivery to Gmail is indicated by:

```text
status=sent
```

### Check Disk Usage

```bash
df -h /
```

![Screenshot-4](Screenshot-4.png)

### Test Disk Alert Logic

Temporarily change the threshold in the disk monitoring script to a value below the current disk usage.

For example:

```bash
THRESHOLD=5
```

Run:

```bash
sudo /usr/local/bin/disk_monitor.sh
```

Check the alert state:

```bash
sudo cat /var/tmp/disk_alert_state
```

After testing, restore:

```bash
THRESHOLD=90
```

Remove the test state file:

```bash
sudo rm -f /var/tmp/disk_alert_state
```

**Important:** Restore the production threshold after testing.

## Current Project Results

The following results were verified during project testing:

- Ubuntu root filesystem usage: approximately 7%.
- Total root filesystem capacity: approximately 39 GB.
- Disk usage alert threshold: 90%.
- Disk monitoring schedule: every 10 minutes.
- Health check schedule: every hour.
- Gmail successfully accepted test alert messages.
- Alert state management successfully tested.
- Cron service confirmed active.

## Future Improvements

Possible future enhancements include:

- CPU usage threshold alerts.
- Memory usage threshold alerts.
- Monitoring multiple mounted filesystems.
- Alert recovery notifications.
- Improved alert state management.
- Log rotation and automatic cleanup.
- System performance dashboards.
- Shell script validation using ShellCheck.

## Conclusion

This project demonstrates practical Linux system administration and advanced Bash scripting skills.

It combines system resource monitoring, automation using Cron, logging, and email notifications to provide a basic automated server health monitoring solution.

The project provides a foundation for developing more advanced Linux monitoring and server administration tools.
