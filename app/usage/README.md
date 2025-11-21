# Usage Statistics Module

User usage tracking and analytics functionality.

---

## Overview

This module handles usage statistics including live user tracking, usage hours calculation, and historical usage data.

---

## Components

### Files

- **`usage_controller.py`**: Route handlers for usage endpoints
- **`usage_model.py`**: Business logic, database operations, and Celery tasks

---

## Features

1. **Live User Tracking**: Track active users in real-time
2. **Usage Hours Calculation**: Calculate usage hours per role
3. **Historical Statistics**: Store and retrieve usage history
4. **Automatic Updates**: Periodic updates via Celery Beat

---

## API Endpoints

### GET /usage

Render usage statistics page.

**Response**: HTML template with:
- Usage statistics for last 7 records
- Live user counts by role
- Usage hours by role
- Historical data visualization

---

## Celery Integration

### Periodic Task: `usage_update_func`

**Schedule**: Every 20 seconds

**Function**: `usage_model.usage_update_func`

**Purpose**:
1. Calculate live user counts by role
2. Calculate usage hours by role
3. Insert statistics into `usage` table
4. Clean up old `user_live` records (>10 minutes)

**Query Logic**:
```sql
WITH ins1 AS (
    SELECT 
        user_live.user_id,
        COALESCE(user_live.created_at::timestamp, NOW()) as created,
        COALESCE(user_live.updated_at::timestamp, NOW()) as updated,
        people.role
    FROM user_live 
    JOIN people ON user_live.user_id = people.id
    WHERE 
        (user_live.created_at BETWEEN (now()::timestamp) 
            AND (now()::timestamp - interval '300 second'))
    OR (user_live.updated_at BETWEEN (now()::timestamp) 
        AND (now()::timestamp - interval '300 second'))
    OR (user_live.created_at < (now()::timestamp) 
        AND (user_live.updated_at IS NULL 
        OR user_live.updated_at > (now()::timestamp - interval '300 second')))
)
SELECT 
    ins1.role,
    count(*) as live_count,
    sum(EXTRACT(EPOCH FROM (ins1.updated - ins1.created)) / (60*60)) as usage_hours,
    now() as time
FROM ins1
GROUP BY role
```

---

## Database Structure

### usage Table

**Columns**:
- `id`: Record identifier (SERIAL PRIMARY KEY)
- `student_live`: Number of active students (INT)
- `student_usage`: Student usage hours (DECIMAL)
- `alumni_live`: Number of active alumni (INT)
- `alumni_usage`: Alumni usage hours (DECIMAL)
- `staff_live`: Number of active staff (INT)
- `staff_usage`: Staff usage hours (DECIMAL)
- `recorded_at`: Statistics timestamp (TIMESTAMP)

### user_live Table

**Columns**:
- `id`: Session identifier (PRIMARY KEY)
- `user_id`: Foreign key to people (UUID)
- `created_at`: Entry timestamp (TIMESTAMP)
- `updated_at`: Last activity timestamp (TIMESTAMP)

---

## Data Functions

### `usage_data_func()`

Retrieves last 7 usage records.

**Query**:
```sql
SELECT 
    id, 
    student_live, 
    student_usage, 
    alumni_live, 
    alumni_usage, 
    staff_live, 
    staff_usage, 
    to_char(recorded_at, 'HH:MI') as recorded_at
FROM usage 
WHERE recorded_at < now() 
ORDER BY recorded_at DESC 
LIMIT 7
```

**Returns**: Array of usage records with formatted time

---

## Usage Calculation

### Live User Count

Counts users who are:
1. Created in last 5 minutes, OR
2. Updated in last 5 minutes, OR
3. Created before now and not updated (still active)

### Usage Hours

Calculates time difference:
```sql
EXTRACT(EPOCH FROM (updated - created)) / (60*60)
```

Converts seconds to hours.

### Role Mapping

- `role = 2`: Staff
- `role = 3`: Alumni
- `role = 4`: Student

---

## Data Flow

### Real-time Tracking

```
1. User enters system
   │
   ▼
2. POST /enter_user
   │  - Insert into user_live
   │  - Set created_at
   │
   ▼
3. User active
   │  - Periodically update updated_at
   │
   ▼
4. User exits
   │
   ▼
5. POST /exit_user
   │  - Update updated_at
```

### Statistics Aggregation

```
1. Celery Beat triggers (every 20 seconds)
   │
   ▼
2. usage_update_func() executes
   │
   ▼
3. Query active users
   │  - Calculate live counts
   │  - Calculate usage hours
   │
   ▼
4. Insert into usage table
   │
   ▼
5. Clean up old user_live records (>10 minutes)
```

---

## Frontend Integration

### Usage Statistics Display

Shows:
- Last 7 usage records
- Live user counts by role
- Usage hours by role
- Time of recording
- Historical trends

### Data Visualization

- Table display of statistics
- Charts showing trends (optional)
- Real-time or periodic updates

---

## Cleanup Process

Old `user_live` records are automatically deleted:

```sql
DELETE FROM user_live 
WHERE updated_at < (now()::timestamp - interval '600 second')
```

**Purpose**: Keep table size manageable and remove inactive sessions

---

## Performance Considerations

1. **Indexes**: Index on `created_at` and `updated_at` for fast queries
2. **Batch Processing**: Celery handles aggregation asynchronously
3. **Data Retention**: Old records cleaned up automatically
4. **Query Optimization**: Efficient time-based queries

---

## Error Handling

Standard response format:
```json
{
    "code": 1,  // 1 = success, 2 = error
    "data": [...],
    "msg": "..."  // Error message if code != 1
}
```

---

## Use Cases

1. **System Monitoring**: Monitor active users
2. **Usage Analytics**: Analyze usage patterns
3. **Capacity Planning**: Plan for peak usage
4. **Performance Metrics**: Track system performance

---

## Testing

### Test Usage Data

```bash
curl http://localhost:8000/usage \
  -H "Cookie: session=your_session"
```

### Verify Celery Task

Check Celery worker logs for:
```
in modal usage_update_func runned by Beat
```

---

## Related Documentation

- [Main README](../../README.md)
- [Architecture Documentation](../../docs/ARCHITECTURE.md)
- [API Documentation](../../docs/API.md)
- [Database Documentation](../../docs/DATABASE.md)

