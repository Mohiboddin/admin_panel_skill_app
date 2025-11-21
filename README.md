# Skiller Admin Dashboard - Backend Documentation

## Table of Contents

1. [Project Overview](#project-overview)
2. [Architecture](#architecture)
3. [Technology Stack](#technology-stack)
4. [Project Structure](#project-structure)
5. [Getting Started](#getting-started)
6. [Documentation Index](#documentation-index)

---

## Project Overview

The Skiller Admin Dashboard is a Flask-based web application designed to manage and monitor a social networking platform for educational institutions. The system provides comprehensive administrative tools for managing users, communities, skills, networks, and authority management.

### Key Features

- **User Management**: Admin, Professor, Alumni, and Student role management
- **Dashboard Analytics**: Real-time user engagement metrics, live user tracking, and statistical visualizations
- **Community Management**: Community creation, management, and member tracking
- **Skill Management**: Skill categorization and user skill tracking
- **Network Management**: Connection tracking and network analytics
- **Authority Management**: Role-based access control and permissions
- **Event-Driven Architecture**: Asynchronous task processing using Celery
- **Real-time Updates**: Live data updates via AJAX requests

---

## Architecture

This project implements a **hybrid architecture** combining:

1. **MVC (Model-View-Controller) Pattern**: Traditional Flask application structure
2. **Event-Driven Architecture**: Asynchronous task processing with Celery
3. **RESTful API**: JSON-based API endpoints for frontend communication
4. **AJAX-Based Frontend**: Asynchronous JavaScript requests for dynamic content updates

### Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                      Frontend (Browser)                      │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │   HTML/CSS   │  │  JavaScript  │  │   AJAX/Fetch │     │
│  │  Templates   │  │   (jQuery)   │  │   Requests   │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└───────────────────────────┬─────────────────────────────────┘
                            │ HTTP/JSON
                            │
┌───────────────────────────▼─────────────────────────────────┐
│                  Flask Application Server                    │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │  Controllers │  │    Models    │  │     Views    │     │
│  │  (Routes)    │  │  (Database)  │  │  (Templates) │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└───────────┬───────────────────┬──────────────────────────────┘
            │                   │
            │                   │
┌───────────▼───────────┐  ┌────▼──────────────────────────────┐
│   PostgreSQL Database │  │      Celery Worker                │
│                       │  │  ┌────────────────────────────┐  │
│  - People             │  │  │  Periodic Tasks (Beat)     │  │
│  - Communities        │  │  │  - Usage Updates (20s)      │  │
│  - Posts              │  │  │  - Test Tasks (10s)         │  │
│  - Skills             │  │  └────────────────────────────┘  │
│  - Network            │  │  ┌────────────────────────────┐  │
│  - Usage Stats        │  │  │  Background Tasks          │  │
│                       │  │  │  - Email Sending           │  │
│                       │  │  │  - Data Processing         │  │
│                       │  │  └────────────────────────────┘  │
└───────────────────────┘  └──────────────────────────────────┘
                                    │
                                    │
                           ┌────────▼────────┐
                           │  Redis Broker   │
                           │  (Message Queue)│
                           └─────────────────┘
```

For detailed architecture documentation, see [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)

---

## Technology Stack

### Backend
- **Flask 2.0.3**: Web framework
- **PostgreSQL**: Relational database with ltree extension for hierarchical data
- **Celery**: Distributed task queue for asynchronous processing
- **Redis**: Message broker and result backend for Celery
- **Flask-Mail**: Email functionality
- **psycopg2**: PostgreSQL adapter
- **bcrypt**: Password hashing

### Frontend
- **HTML5/CSS3**: Markup and styling
- **JavaScript (ES6+)**: Client-side logic
- **jQuery**: DOM manipulation and AJAX utilities
- **AdminLTE**: Admin dashboard template
- **Chart.js**: Data visualization
- **Bootstrap 4**: Responsive UI framework

### Development Tools
- **Python 3.8+**: Programming language
- **Virtual Environment**: Dependency isolation

---

## Project Structure

```
admin_deploy-master/
├── app/
│   ├── __init__.py              # Flask app initialization, Celery setup
│   ├── view.py                  # Main routes and Celery tasks
│   ├── db.py                    # Database connection utilities
│   ├── celery_init.py           # Celery configuration (empty, config in __init__.py)
│   │
│   ├── auth_backend/            # Authentication module
│   │   ├── authentication_controller.py
│   │   ├── authentication_modal.py
│   │   └── login_required.py
│   │
│   ├── dashboard_backend/       # Dashboard analytics
│   │   ├── dashboard_controller.py
│   │   └── dashboard_modal.py
│   │
│   ├── authority_backend/       # Authority/role management
│   │   ├── authority_controller.py
│   │   └── authority_modal.py
│   │
│   ├── user_backend/            # User management
│   │   ├── user_controller.py
│   │   └── user_modal.py
│   │
│   ├── communities_backend/      # Community management
│   │   ├── communities_controller.py
│   │   └── communities_modal.py
│   │
│   ├── skill_backend/           # Skill management
│   │   ├── skill_controller.py
│   │   └── skill_model.py
│   │
│   ├── network_backend/         # Network/connection management
│   │   ├── network_controller.py
│   │   └── network_model.py
│   │
│   ├── usage/                   # Usage statistics
│   │   ├── usage_controller.py
│   │   └── usage_model.py
│   │
│   ├── static/                  # Static assets
│   │   ├── js/                  # JavaScript files
│   │   ├── css/                 # Stylesheets
│   │   ├── dist/                # AdminLTE compiled assets
│   │   └── plugins/             # Third-party plugins
│   │
│   └── templates/               # Jinja2 templates
│       ├── layouts/             # Base templates
│       ├── dashboard/           # Dashboard pages
│       ├── authentication/     # Auth pages
│       ├── user/                # User management pages
│       ├── community/           # Community pages
│       ├── skills/              # Skill pages
│       ├── network/             # Network pages
│       └── authority/           # Authority pages
│
├── run.py                       # Application entry point
├── requirements.txt             # Python dependencies
├── skiller.sql                 # Database schema
└── docs/                        # Documentation
    ├── ARCHITECTURE.md
    ├── FRONTEND.md
    ├── API.md
    ├── DATABASE.md
    └── SETUP.md
```

---

## Getting Started

### Prerequisites

- Python 3.8 or higher
- PostgreSQL 12 or higher
- Redis server
- pip (Python package manager)

### Installation

1. **Clone the repository**
   ```bash
   cd admin_deploy-master/admin_deploy-master
   ```

2. **Create virtual environment**
   ```bash
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```

3. **Install dependencies**
   ```bash
   pip install -r requirements.txt
   ```

4. **Set up PostgreSQL database**
   ```bash
   psql -U postgres -W
   \i skiller.sql
   ```

5. **Configure database connection**
   Edit `app/db.py` with your database credentials:
   ```python
   def connect_db():    
       con = psycopg2.connect(
           dbname='skiller',
           user='your_username',
           host='your_host',
           password='your_password')
       return con
   ```

6. **Start Redis server**
   ```bash
   redis-server
   ```

7. **Run Celery worker** (in a separate terminal)
   ```bash
   celery -A app.celery worker --loglevel=info
   ```

8. **Run Celery beat** (in another terminal, for periodic tasks)
   ```bash
   celery -A app.celery beat --loglevel=info
   ```

9. **Run Flask application**
   ```bash
   python run.py
   ```

10. **Access the application**
    - Open browser: `http://localhost:8000`
    - Login page: `http://localhost:8000/login`

For detailed setup instructions, see [docs/SETUP.md](docs/SETUP.md)

---

## Documentation Index

### Core Documentation

- **[Architecture Documentation](docs/ARCHITECTURE.md)**: Detailed explanation of event-driven architecture, Celery integration, and system design
- **[Frontend Documentation](docs/FRONTEND.md)**: AJAX requests, asynchronous patterns, and frontend-backend communication
- **[API Documentation](docs/API.md)**: Complete API endpoint reference with request/response formats
- **[Database Documentation](docs/DATABASE.md)**: Database schema, relationships, and query patterns
- **[Setup Guide](docs/SETUP.md)**: Detailed installation and configuration instructions

### Module-Specific Documentation

- **[Authentication Module](app/auth_backend/README.md)**: Authentication flow and security
- **[Dashboard Module](app/dashboard_backend/README.md)**: Analytics and real-time data
- **[User Management](app/user_backend/README.md)**: User CRUD operations
- **[Community Management](app/communities_backend/README.md)**: Community features
- **[Skill Management](app/skill_backend/README.md)**: Skill tracking system
- **[Network Management](app/network_backend/README.md)**: Connection management
- **[Usage Statistics](app/usage/README.md)**: Usage tracking and analytics

---

## Key Concepts

### Event-Driven Architecture

The application uses Celery for asynchronous task processing. Key components:

- **Celery Workers**: Process background tasks
- **Celery Beat**: Schedules periodic tasks
- **Redis**: Message broker for task queue
- **Periodic Tasks**: Automatically executed at intervals

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for details.

### AJAX Asynchronous Requests

The frontend uses Fetch API and jQuery for asynchronous communication:

- **Real-time Updates**: Dashboard charts update without page refresh
- **Form Submissions**: Login, registration, and data entry via AJAX
- **Data Fetching**: Dynamic content loading

See [docs/FRONTEND.md](docs/FRONTEND.md) for details.

---

## Development

### Running in Development Mode

```bash
python run.py
```

The application runs with `debug=True` on `http://0.0.0.0:8000`

### Testing Celery

```bash
# Test endpoint
curl http://localhost:8000/testing_celery
```

### Testing Email

```bash
# Test endpoint
curl http://localhost:8000/testing_mail
```

---

## Contributing

1. Follow the existing code structure
2. Maintain documentation for new features
3. Use meaningful commit messages
4. Test thoroughly before submitting

---

## License

[Specify your license here]

---

## Support

For issues and questions, please contact the development team.

---

**Last Updated**: [Current Date]
**Version**: 1.0.0

