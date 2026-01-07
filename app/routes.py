from flask import render_template, request, jsonify
from app import app

@app.route('/')
def index():
    return render_template('index.html')

@app.route('/dashboard')
def dashboard():
    return render_template('dashboard.html')

@app.route('/api/status')
def api_status():
    # This would connect to actual services in a real implementation
    status_data = {
        'inventory': {'status': 'active', 'last_scan': '2025-12-14 10:30:00', 'devices_found': 1247},
        'patch_compliance': {'compliance_rate': 94.2, 'critical_patches_missing': 3, 'servers_monitored': 102},
        'vulnerabilities': {'critical': 2, 'high': 5, 'medium': 18, 'low': 32},
        'reboot_schedule': {'pending_reboots': 7, 'last_week_completion': 100},
        'pid_compliance': {'compliance_rate': 97.8, 'issues_found': 2},
        'security_baseline': {'compliance_rate': 91.5, 'drifts_detected': 8}
    }
    return jsonify(status_data)