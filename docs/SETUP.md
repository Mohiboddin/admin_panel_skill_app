# Setup and Deployment Guide

Complete guide for setting up and deploying the Skiller Admin Dashboard.

---

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Local Development Setup](#local-development-setup)
3. [Database Setup](#database-setup)
4. [Redis Setup](#redis-setup)
5. [Celery Setup](#celery-setup)
6. [Application Configuration](#application-configuration)
7. [Running the Application](#running-the-application)
8. [Production Deployment](#production-deployment)
9. [Troubleshooting](#troubleshooting)

---

## Prerequisites

### Required Software

1. **Python 3.8+**
   ```bash
   python --version  # Should be 3.8 or higher
   ```

2. **PostgreSQL 12+**
   ```bash
   psql --version
   ```

3. **Redis Server**
   ```bash
   redis-server --version
   ```

4. **pip** (Python package manager)
   ```bash
   pip --version
   ```

### Optional but Recommended

- **Git**: Version control
- **Virtual Environment**: Python dependency isolation
- **PostgreSQL Client Tools**: For database management

---

## Local Development Setup

### Step 1: Clone Repository

```bash
cd admin_deploy-master/admin_deploy-master
```

### Step 2: Create Virtual Environment

**Windows**:
```bash
python -m venv venv
venv\Scripts\activate
```

**Linux/Mac**:
```bash
python3 -m venv venv
source venv/bin/activate
```

### Step 3: Install Dependencies

```bash
pip install -r requirements.txt
```

**Note**: If `psycopg2` installation fails, you may need to install PostgreSQL development libraries:

**Ubuntu/Debian**:
```bash
sudo apt-get install libpq-dev python3-dev
```

**Windows**: Use the provided wheel file:
```bash
pip install psycopg2-2.9.3-cp38-cp38-win_amd64.whl
```

**Mac**:
```bash
brew install postgresql
```

---

## Database Setup

### Step 1: Install PostgreSQL

Download and install from: https://www.postgresql.org/download/

### Step 2: Create Database

```bash
# Connect to PostgreSQL
psql -U postgres

# Create database
CREATE DATABASE skiller;

# Exit psql
\q
```

### Step 3: Run Schema Script

```bash
# Connect to database
psql -U postgres -d skiller

# Run schema script
\i skiller.sql

# Or from command line
psql -U postgres -d skiller -f skiller.sql
```

### Step 4: Verify Setup

```bash
psql -U postgres -d skiller

# Check tables
\dt

# Check extensions
\dx

# Should show: ltree, uuid-ossp
```

---

## Redis Setup

### Step 1: Install Redis

**Windows**:
- Download from: https://github.com/microsoftarchive/redis/releases
- Or use WSL (Windows Subsystem for Linux)

**Linux (Ubuntu/Debian)**:
```bash
sudo apt-get update
sudo apt-get install redis-server
```

**Mac**:
```bash
brew install redis
```

### Step 2: Start Redis Server

```bash
redis-server
```

**Verify Redis is running**:
```bash
redis-cli ping
# Should return: PONG
```

### Step 3: Configure Redis (Optional)

Edit `redis.conf` for production settings:
- Set password
- Configure persistence
- Set memory limits

---

## Celery Setup

### Step 1: Verify Celery Installation

Celery should be installed via `requirements.txt`. Verify:

```bash
celery --version
```

### Step 2: Start Celery Worker

Open a new terminal window:

```bash
# Activate virtual environment
source venv/bin/activate  # Linux/Mac
# or
venv\Scripts\activate  # Windows

# Start worker
celery -A app.celery worker --loglevel=info
```

**With concurrency**:
```bash
celery -A app.celery worker --loglevel=info --concurrency=4
```

### Step 3: Start Celery Beat

Open another terminal window:

```bash
# Activate virtual environment
source venv/bin/activate  # Linux/Mac
# or
venv\Scripts\activate  # Windows

# Start beat scheduler
celery -A app.celery beat --loglevel=info
```

**Note**: Celery Beat creates schedule files:
- `celerybeat-schedule.dat`
- `celerybeat-schedule.dir`
- `celerybeat-schedule.bak`

---

## Application Configuration

### Step 1: Database Configuration

Edit `app/db.py`:

```python
def connect_db():    
    con = psycopg2.connect(
        dbname='skiller',           # Database name
        user='postgres',            # Database user
        host='localhost',           # Database host
        password='your_password'    # Database password
    )
    return con
```

**For remote database**:
```python
def connect_db():    
    con = psycopg2.connect(
        dbname='skiller',
        user='your_username',
        host='your_host.amazonaws.com',
        password='your_password',
        port=5432
    )
    return con
```

### Step 2: Redis Configuration

Edit `app/__init__.py` if needed:

```python
app.config.update(
    CELERY_BROKER_URL='redis://localhost:6379',
    CELERY_RESULT_BACKEND='redis://localhost:6379'
)
```

**For remote Redis**:
```python
CELERY_BROKER_URL='redis://username:password@host:6379/0'
```

### Step 3: Email Configuration

Edit `app/__init__.py`:

```python
app.config['MAIL_SERVER']='smtp.gmail.com'
app.config['MAIL_PORT']=465
app.config['MAIL_USERNAME']='your_email@gmail.com'
app.config['MAIL_PASSWORD']='your_app_password'  # Use app password for Gmail
app.config['MAIL_USE_TLS']=False
app.config['MAIL_USE_SSL']=True
```

**Gmail App Password**:
1. Enable 2-factor authentication
2. Generate app password: https://myaccount.google.com/apppasswords
3. Use app password instead of regular password

### Step 4: Secret Key

Edit `app/__init__.py`:

```python
app.secret_key = "your-secret-key-here"  # Change in production!
```

**Generate secret key**:
```python
import secrets
secrets.token_hex(32)
```

---

## Running the Application

### Development Mode

1. **Start Redis** (Terminal 1):
   ```bash
   redis-server
   ```

2. **Start Celery Worker** (Terminal 2):
   ```bash
   celery -A app.celery worker --loglevel=info
   ```

3. **Start Celery Beat** (Terminal 3):
   ```bash
   celery -A app.celery beat --loglevel=info
   ```

4. **Start Flask Application** (Terminal 4):
   ```bash
   python run.py
   ```

5. **Access Application**:
   - Open browser: `http://localhost:8000`
   - Login: `http://localhost:8000/login`

### Quick Start Script (Optional)

Create `start_dev.sh` (Linux/Mac):

```bash
#!/bin/bash

# Start Redis
redis-server &
REDIS_PID=$!

# Start Celery Worker
celery -A app.celery worker --loglevel=info &
CELERY_PID=$!

# Start Celery Beat
celery -A app.celery beat --loglevel=info &
BEAT_PID=$!

# Start Flask
python run.py &
FLASK_PID=$!

echo "All services started. PIDs: Redis=$REDIS_PID, Celery=$CELERY_PID, Beat=$BEAT_PID, Flask=$FLASK_PID"
echo "Press Ctrl+C to stop all services"

# Wait for interrupt
trap "kill $REDIS_PID $CELERY_PID $BEAT_PID $FLASK_PID" EXIT
wait
```

Make executable:
```bash
chmod +x start_dev.sh
./start_dev.sh
```

---

## Production Deployment

### 1. Environment Variables

Create `.env` file (use `python-dotenv`):

```env
DATABASE_URL=postgresql://user:password@host:5432/skiller
REDIS_URL=redis://host:6379/0
SECRET_KEY=your-secret-key-here
MAIL_USERNAME=your-email@gmail.com
MAIL_PASSWORD=your-app-password
FLASK_ENV=production
```

### 2. Use Production WSGI Server

**Gunicorn** (recommended):

```bash
pip install gunicorn
gunicorn -w 4 -b 0.0.0.0:8000 app:app
```

**uWSGI**:

```bash
pip install uwsgi
uwsgi --http :8000 --module app:app --processes 4
```

### 3. Systemd Services (Linux)

**Flask Service** (`/etc/systemd/system/skiller-flask.service`):

```ini
[Unit]
Description=Skiller Flask Application
After=network.target

[Service]
User=www-data
WorkingDirectory=/path/to/admin_deploy-master/admin_deploy-master
Environment="PATH=/path/to/venv/bin"
ExecStart=/path/to/venv/bin/gunicorn -w 4 -b 127.0.0.1:8000 app:app

[Install]
WantedBy=multi-user.target
```

**Celery Worker** (`/etc/systemd/system/skiller-celery.service`):

```ini
[Unit]
Description=Skiller Celery Worker
After=network.target redis.service

[Service]
User=www-data
WorkingDirectory=/path/to/admin_deploy-master/admin_deploy-master
Environment="PATH=/path/to/venv/bin"
ExecStart=/path/to/venv/bin/celery -A app.celery worker --loglevel=info

[Install]
WantedBy=multi-user.target
```

**Celery Beat** (`/etc/systemd/system/skiller-celery-beat.service`):

```ini
[Unit]
Description=Skiller Celery Beat
After=network.target redis.service

[Service]
User=www-data
WorkingDirectory=/path/to/admin_deploy-master/admin_deploy-master
Environment="PATH=/path/to/venv/bin"
ExecStart=/path/to/venv/bin/celery -A app.celery beat --loglevel=info

[Install]
WantedBy=multi-user.target
```

**Enable and start services**:
```bash
sudo systemctl enable skiller-flask
sudo systemctl enable skiller-celery
sudo systemctl enable skiller-celery-beat

sudo systemctl start skiller-flask
sudo systemctl start skiller-celery
sudo systemctl start skiller-celery-beat
```

### 4. Nginx Reverse Proxy

**Configuration** (`/etc/nginx/sites-available/skiller`):

```nginx
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    location /static {
        alias /path/to/admin_deploy-master/admin_deploy-master/app/static;
    }
}
```

**Enable site**:
```bash
sudo ln -s /etc/nginx/sites-available/skiller /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

### 5. SSL Certificate (Let's Encrypt)

```bash
sudo apt-get install certbot python3-certbot-nginx
sudo certbot --nginx -d your-domain.com
```

### 6. Database Backup

**Automated Backup Script**:

```bash
#!/bin/bash
DATE=$(date +%Y%m%d_%H%M%S)
pg_dump -U postgres skiller > /backups/skiller_$DATE.sql
```

**Cron Job** (daily at 2 AM):
```bash
0 2 * * * /path/to/backup_script.sh
```

---

## Troubleshooting

### Database Connection Issues

**Error**: `psycopg2.OperationalError: could not connect to server`

**Solutions**:
1. Check PostgreSQL is running: `sudo systemctl status postgresql`
2. Verify connection settings in `app/db.py`
3. Check firewall rules
4. Verify database exists: `psql -U postgres -l`

### Redis Connection Issues

**Error**: `Error 111 connecting to localhost:6379`

**Solutions**:
1. Check Redis is running: `redis-cli ping`
2. Verify Redis configuration
3. Check Redis logs: `tail -f /var/log/redis/redis-server.log`

### Celery Worker Not Starting

**Error**: `ImportError: No module named 'app'`

**Solutions**:
1. Ensure you're in the correct directory
2. Activate virtual environment
3. Check Python path: `python -c "import sys; print(sys.path)"`

### Celery Beat Schedule Not Working

**Solutions**:
1. Check beat is running: `ps aux | grep celery`
2. Check schedule file permissions
3. Restart beat: `pkill -f "celery.*beat"`

### Port Already in Use

**Error**: `Address already in use`

**Solutions**:
1. Find process: `lsof -i :8000` (Linux/Mac) or `netstat -ano | findstr :8000` (Windows)
2. Kill process: `kill -9 <PID>`
3. Use different port in `run.py`

### Import Errors

**Error**: `ModuleNotFoundError`

**Solutions**:
1. Activate virtual environment
2. Reinstall dependencies: `pip install -r requirements.txt`
3. Check Python version: `python --version`

---

## Verification Checklist

After setup, verify:

- [ ] PostgreSQL database created and schema loaded
- [ ] Redis server running
- [ ] Celery worker running
- [ ] Celery beat running
- [ ] Flask application accessible at `http://localhost:8000`
- [ ] Login page loads
- [ ] Can create test user and login
- [ ] Dashboard loads with data
- [ ] Celery tasks execute (check logs)
- [ ] Email sending works (if configured)

---

## Additional Resources

- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Redis Documentation](https://redis.io/documentation)
- [Celery Documentation](https://docs.celeryproject.org/)
- [Flask Documentation](https://flask.palletsprojects.com/)

---

**Related Documentation**:
- [Architecture Documentation](ARCHITECTURE.md) - System architecture
- [Database Documentation](DATABASE.md) - Database schema
- [API Documentation](API.md) - API endpoints

