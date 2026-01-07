from flask import Flask
from flask_sqlalchemy import SQLAlchemy
import os

# Initialize the app and database
app = Flask(__name__)
app.config['SECRET_KEY'] = os.environ.get('SECRET_KEY', 'fallback-secret-key-for-development')

# Use a temporary database file for cloud environments (ephemeral storage)
if os.getenv('K_SERVICE') or os.getenv('AWS_ECS_CLUSTER') or os.getenv('AWS_APPRUNNER_SERVICE') or os.getenv('RAILWAY') or os.getenv('ENVIRONMENT') == 'production':
    # Running on cloud environment with ephemeral storage
    app.config['SQLALCHEMY_DATABASE_URI'] = 'sqlite:////tmp/it_ops.db'
else:
    # Running locally
    app.config['SQLALCHEMY_DATABASE_URI'] = 'sqlite:///it_ops.db'

app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

db = SQLAlchemy(app)

# Import modules
from app.modules import inventory, patch_management, vulnerability, reboot, pid_compliance, security_baseline

# Register blueprints
app.register_blueprint(inventory.bp)
app.register_blueprint(patch_management.bp)
app.register_blueprint(vulnerability.bp)
app.register_blueprint(reboot.bp)
app.register_blueprint(pid_compliance.bp)
app.register_blueprint(security_baseline.bp)

# Import routes after blueprints to avoid circular imports
from app import routes