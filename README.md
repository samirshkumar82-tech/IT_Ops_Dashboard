# IT Operations Dashboard

A comprehensive web application for managing IT operations including inventory, patch compliance, vulnerability management, reboot scheduling, PID compliance, and security baseline enforcement.

## Features

1. **Inventory Management**
   - Dynamic scanning of all devices (servers, network, storage)
   - Centralized data collection for billing and CMDB sync
   - Monitoring validation

2. **Patch Compliance Reporting**
   - Integration with tools like SCCM and PowerIB
   - Power Platform (Power App) implementation
   - Server agent monitoring (100+ servers)

3. **Vulnerability Management**
   - Qualys vulnerability reporting integration
   - Vulnerability prioritization and tracking

4. **Weekly Reboot Management**
   - Pre-check automation
   - Reboot scheduling and execution
   - Post-check validation
   - Integration with patch activities

5. **PID (Privilege ID Management) Compliance**
   - Privileged account monitoring
   - Compliance check reporting

6. **Security Baseline Hardening Compliance**
   - Configuration compliance verification
   - Baseline drift detection

## Installation

1. Clone the repository:
   ```
   git clone <repository-url>
   cd IT_Ops_Dashboard
   ```

2. Create a virtual environment:
   ```
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```

3. Install dependencies:
   ```
   pip install -r requirements.txt
   ```

4. Run the application:
   ```
   python run.py
   ```

5. Access the dashboard at `http://localhost:5000`

## Project Structure

```
IT_Ops_Dashboard/
├── app/
│   ├── __init__.py
│   ├── routes.py
│   ├── static/
│   │   ├── css/
│   │   └── js/
│   ├── templates/
│   │   ├── base.html
│   │   ├── index.html
│   │   ├── dashboard.html
│   │   └── modules/
│   └── modules/
│       ├── inventory.py
│       ├── patch_management.py
│       ├── vulnerability.py
│       ├── reboot.py
│       ├── pid_compliance.py
│       └── security_baseline.py
├── requirements.txt
└── README.md
```

## Technologies Used

- **Backend**: Python Flask
- **Frontend**: HTML, CSS, JavaScript with Bootstrap 5
- **Database**: SQLite (can be replaced with PostgreSQL, MySQL, etc.)
- **Charts**: Chart.js
- **Icons**: Bootstrap Icons

## API Endpoints

### Main Routes
- `/` - Home page
- `/dashboard` - Main dashboard with overview metrics

### Inventory Management
- `/inventory` - Inventory management dashboard
- `/inventory/scan` - Device scanning interface
- `/inventory/devices` - Device listing
- `/inventory/api/devices` - Get device list (JSON)
- `/inventory/api/scan/start` - Start device scan
- `/inventory/api/scan/status` - Get scan status

### Patch Management
- `/patch-management` - Patch compliance dashboard
- `/patch-management/reports` - Compliance reports
- `/patch-management/servers` - Server listing
- `/patch-management/api/compliance` - Get compliance data (JSON)
- `/patch-management/api/servers` - Get server list (JSON)

### Vulnerability Management
- `/vulnerability` - Vulnerability management dashboard
- `/vulnerability/reports` - Vulnerability reports
- `/vulnerability/scans` - Scan management
- `/vulnerability/api/vulnerabilities` - Get vulnerability list (JSON)
- `/vulnerability/api/summary` - Get vulnerability summary (JSON)

### Reboot Management
- `/reboot` - Reboot management dashboard
- `/reboot/schedule` - Reboot scheduling
- `/reboot/history` - Reboot history
- `/reboot/api/schedule` - Get reboot schedule (JSON)
- `/reboot/api/history` - Get reboot history (JSON)

### PID Compliance
- `/pid-compliance` - PID compliance dashboard
- `/pid-compliance/accounts` - Account listing
- `/pid-compliance/reports` - Compliance reports
- `/pid-compliance/api/compliance` - Get compliance data (JSON)
- `/pid-compliance/api/accounts` - Get account list (JSON)

### Security Baseline
- `/security-baseline` - Security baseline dashboard
- `/security-baseline/baselines` - Baseline management
- `/security-baseline/drifts` - Configuration drifts
- `/security-baseline/api/compliance` - Get compliance data (JSON)
- `/security-baseline/api/drifts` - Get drift list (JSON)

## Customization

To customize the application for your environment:

1. Modify the database connection in `app/__init__.py`
2. Update the API endpoints in each module file to connect to your actual systems
3. Customize the templates in `app/templates/` to match your branding
4. Add additional modules in `app/modules/` as needed

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a pull request

## License

This project is licensed under the MIT License.