# Architecture Documentation

## Event-Driven Architecture Overview

This application implements an **event-driven architecture** using Celery for asynchronous task processing. This architecture allows the system to handle long-running tasks, scheduled operations, and background processing without blocking the main application thread.

---

## Table of Contents

1. [Event-Driven Architecture Concepts](#event-driven-architecture-concepts)
2. [Celery Integration](#celery-integration)
3. [Task Types](#task-types)
4. [Message Queue System](#message-queue-system)
5. [Periodic Tasks (Celery Beat)](#periodic-tasks-celery-beat)
6. [Task Execution Flow](#task-execution-flow)
7. [Configuration](#configuration)

---

## Event-Driven Architecture Concepts

### What is Event-Driven Architecture?

Event-driven architecture (EDA) is a software architecture pattern that promotes the production, detection, consumption of, and reaction to events. In this application:

- **Events**: Tasks that need to be processed asynchronously
- **Producers**: Flask routes that create tasks
- **Consumers**: Celery workers that process tasks
- **Message Broker**: Redis that queues tasks

### Benefits

1. **Non-blocking Operations**: Long-running tasks don't block HTTP requests
2. **Scalability**: Multiple workers can process tasks in parallel
3. **Reliability**: Tasks are queued and retried on failure
4. **Scheduled Execution**: Periodic tasks run automatically
5. **Decoupling**: Frontend and backend are loosely coupled

---

## Celery Integration

### Celery Setup

The Celery application is initialized in `app/__init__.py`:

```python
from celery import Celery

def make_celery(app):
    celery = Celery(
        app.import_name,
        backend=app.config['CELERY_RESULT_BACKEND'],
        broker=app.config['CELERY_BROKER_URL']
    )
    
    class ContextTask(celery.Task):
        def __call__(self, *args, **kwargs):
            with app.app_context():
                return self.run(*args, **kwargs)
    
    celery.Task = ContextTask
    return celery
```

### Key Components

#### 1. Celery Application Instance
- **Location**: `app/__init__.py`
- **Purpose**: Main Celery application that manages tasks
- **Configuration**: Uses Redis as both broker and result backend

#### 2. Redis Configuration
```python
app.config.update(
    CELERY_BROKER_URL='redis://localhost:6379',
    CELERY_RESULT_BACKEND='redis://localhost:6379'
)
```

#### 3. Context Task
- Ensures Flask application context is available in tasks
- Allows database access and other Flask features in Celery tasks

---

## Task Types

### 1. Background Tasks

Tasks that execute asynchronously when triggered:

#### Example: `add_together` Task
```python
@celery.task()
def add_together():
    con=connect_db()
    cur = con.cursor()
    sql=f'INSERT INTO public.test( name, email) VALUES ( \'Mohib from worker\', \'mohib@gmail.com\');'
    cur.execute(sql)
    db_close(cur,con)
    print('celery working display on celery console')
    return
```

**Usage**:
```python
result = add_together.delay()  # Async execution
```

**Characteristics**:
- Executes immediately when called
- Returns immediately (non-blocking)
- Runs in background worker
- Can return results via result backend

### 2. Periodic Tasks (Scheduled)

Tasks that run automatically at specified intervals:

#### Example: `usage_update_func` Task
```python
@celery.task()
def usage_update_func():
    # Calculates user usage statistics
    # Updates usage table every 20 seconds
    # Cleans up old user_live records
    return
```

**Scheduling**:
```python
@celery.on_after_configure.connect
def setup_periodic_tasks(sender, **kwargs):
    sender.add_periodic_task(20.0, usage_model.usage_update_func, name="usage update")
    sender.add_periodic_task(10.0, view.return_somthing, name="return_somthing")
```

**Characteristics**:
- Runs automatically at intervals
- No manual triggering required
- Useful for maintenance, cleanup, and statistics
- Managed by Celery Beat scheduler

---

## Message Queue System

### Redis as Message Broker

Redis serves as the message queue system:

```
┌─────────────┐         ┌─────────────┐         ┌─────────────┐
│   Flask     │────────▶│    Redis    │────────▶│   Celery    │
│ Application │  Task   │   Broker    │  Task   │   Worker    │
│             │◀────────│             │◀────────│             │
└─────────────┘ Result  └─────────────┘ Result  └─────────────┘
```

### Message Flow

1. **Task Creation**: Flask route creates a task
   ```python
   result = add_together.delay()
   ```

2. **Task Queuing**: Task is sent to Redis broker
   - Task serialized to JSON
   - Stored in Redis queue
   - Assigned unique task ID

3. **Task Consumption**: Celery worker picks up task
   - Worker polls Redis for tasks
   - Deserializes task
   - Executes task function

4. **Result Storage**: Results stored in Redis
   - Task result serialized
   - Stored with task ID
   - Available for retrieval

### Redis Data Structures

- **Task Queue**: List of pending tasks
- **Result Backend**: Hash of task results
- **Beat Schedule**: Sorted set of periodic tasks

---

## Periodic Tasks (Celery Beat)

### Celery Beat Scheduler

Celery Beat is a scheduler that triggers periodic tasks:

```bash
celery -A app.celery beat --loglevel=info
```

### Configured Periodic Tasks

#### 1. Usage Update Task
- **Interval**: Every 20 seconds
- **Function**: `usage_model.usage_update_func`
- **Purpose**: 
  - Calculate user usage statistics
  - Update usage table with live user counts
  - Calculate usage hours per role
  - Clean up old user_live records

**Implementation**:
```python
@celery.task()
def usage_update_func():
    # Complex SQL query to calculate:
    # - Student live count and usage hours
    # - Alumni live count and usage hours
    # - Staff live count and usage hours
    # - Record timestamp
    
    # Insert into usage table
    # Delete old user_live records (>10 minutes)
    return
```

#### 2. Test Task
- **Interval**: Every 10 seconds
- **Function**: `view.return_somthing`
- **Purpose**: Testing Celery Beat functionality

### Beat Schedule File

Celery Beat stores schedule in:
- `celerybeat-schedule.dat`: Binary schedule data
- `celerybeat-schedule.dir`: Directory for schedule files

---

## Task Execution Flow

### Background Task Flow

```
1. HTTP Request
   │
   ▼
2. Flask Route Handler
   │
   ▼
3. Create Celery Task
   │  result = task.delay()
   │
   ▼
4. Task Sent to Redis
   │  [Task queued]
   │
   ▼
5. Celery Worker Picks Task
   │  [Worker polling Redis]
   │
   ▼
6. Task Execution
   │  [Running in worker process]
   │
   ▼
7. Result Stored in Redis
   │  [Result available]
   │
   ▼
8. HTTP Response (immediate)
   │  [Task ID returned]
```

### Periodic Task Flow

```
1. Celery Beat Scheduler
   │  [Checking schedule]
   │
   ▼
2. Time Interval Reached
   │  [20 seconds elapsed]
   │
   ▼
3. Task Created
   │  [usage_update_func.delay()]
   │
   ▼
4. Task Sent to Redis
   │  [Queued]
   │
   ▼
5. Worker Executes Task
   │  [Processing]
   │
   ▼
6. Task Completes
   │  [Result stored]
   │
   ▼
7. Wait for Next Interval
   │  [Scheduler continues]
```

---

## Configuration

### Celery Configuration

**Location**: `app/__init__.py`

```python
# Broker URL (where tasks are queued)
CELERY_BROKER_URL='redis://localhost:6379'

# Result Backend (where results are stored)
CELERY_RESULT_BACKEND='redis://localhost:6379'

# Timezone
CELERY_TIMEZONE='UTC'
```

### Worker Configuration

**Starting Workers**:
```bash
# Single worker
celery -A app.celery worker --loglevel=info

# Multiple workers (concurrency)
celery -A app.celery worker --loglevel=info --concurrency=4

# Named worker
celery -A app.celery worker --loglevel=info -n worker1@%h
```

### Beat Configuration

**Starting Beat**:
```bash
celery -A app.celery beat --loglevel=info
```

**Beat Schedule File**:
- Default: `celerybeat-schedule`
- Custom: `celery -A app.celery beat -s /path/to/schedule`

---

## Task Examples

### Example 1: Database Operation

```python
@celery.task()
def add_together():
    con=connect_db()
    cur = con.cursor()
    sql=f'INSERT INTO public.test( name, email) VALUES ( \'Mohib from worker\', \'mohib@gmail.com\');'
    cur.execute(sql)
    db_close(cur,con)
    return
```

**Usage in Route**:
```python
@app.route("/testing_celery", methods=["GET"])
def testing_celery():
    result = add_together.delay()
    return 'celery working'
```

### Example 2: Usage Statistics Update

```python
@celery.task()
def usage_update_func():
    # Calculate usage statistics
    # Update database
    # Clean up old records
    return
```

**Automatic Execution**: Runs every 20 seconds via Celery Beat

### Example 3: Email Sending (Potential)

```python
@celery.task()
def send_email_task(recipient, subject, body):
    msg = Message(subject, sender='admin@example.com', recipients=[recipient])
    msg.body = body
    mail.send(msg)
    return 'Email sent'
```

**Usage**:
```python
send_email_task.delay(email, 'Subject', 'Body')
```

---

## Monitoring and Debugging

### Monitoring Tasks

1. **Flower** (Recommended):
   ```bash
   pip install flower
   celery -A app.celery flower
   ```
   Access at: `http://localhost:5555`

2. **Redis CLI**:
   ```bash
   redis-cli
   > KEYS *
   > LLEN celery
   ```

3. **Celery Inspect**:
   ```bash
   celery -A app.celery inspect active
   celery -A app.celery inspect scheduled
   celery -A app.celery inspect stats
   ```

### Debugging

1. **Enable Logging**:
   ```python
   import logging
   logging.basicConfig(level=logging.INFO)
   ```

2. **Task Logging**:
   ```python
   @celery.task()
   def my_task():
       logger = my_task.get_logger()
       logger.info("Task started")
   ```

3. **Error Handling**:
   ```python
   @celery.task(bind=True)
   def my_task(self):
       try:
           # Task logic
       except Exception as exc:
           raise self.retry(exc=exc, countdown=60, max_retries=3)
   ```

---

## Best Practices

1. **Idempotency**: Tasks should be idempotent (safe to retry)
2. **Error Handling**: Always handle exceptions in tasks
3. **Resource Management**: Close database connections properly
4. **Task Size**: Keep tasks focused and small
5. **Result Storage**: Don't store large results in Redis
6. **Monitoring**: Monitor task queues and worker health
7. **Retry Logic**: Implement retry for transient failures

---

## Production Considerations

1. **Multiple Workers**: Run multiple workers for scalability
2. **Separate Beat**: Run Celery Beat on separate server
3. **Redis Persistence**: Configure Redis persistence
4. **Task Timeouts**: Set appropriate task timeouts
5. **Rate Limiting**: Implement rate limiting for tasks
6. **Monitoring**: Use Flower or similar for monitoring
7. **Logging**: Centralized logging for all workers

---

## Summary

The event-driven architecture in this application provides:

- ✅ Asynchronous task processing
- ✅ Scheduled periodic tasks
- ✅ Scalable worker system
- ✅ Non-blocking HTTP requests
- ✅ Reliable task execution
- ✅ Decoupled components

This architecture enables the application to handle background processing, scheduled maintenance, and real-time statistics updates efficiently without impacting user experience.

---

**Related Documentation**:
- [Frontend Documentation](FRONTEND.md) - AJAX and asynchronous requests
- [API Documentation](API.md) - API endpoints
- [Setup Guide](SETUP.md) - Installation and configuration

