# Network Management Module

Network connection tracking and analytics functionality.

---

## Overview

This module handles network/connection management including tracking successful and unsuccessful connections, and providing connection statistics.

---

## Components

### Files

- **`network_controller.py`**: Route handlers for network endpoints
- **`network_model.py`**: Business logic and database operations

---

## Features

1. **Connection Tracking**: Track successful and unsuccessful connections
2. **Date-wise Statistics**: Connection statistics by date
3. **Connection Analytics**: Visualize connection trends

---

## API Endpoints

### GET /network

Render network analytics page.

**Response**: HTML template with network analytics dashboard

---

### GET /connection_date_wise

Get connection statistics by date (last 10 days).

**Response** (Success):
```json
{
    "data": [
        {
            "date": "2024-01-01",
            "count": 10,
            "type": 1  // 1 = successful, 2 = unsuccessful
        },
        {
            "date": "2024-01-02",
            "count": 5,
            "type": 2
        }
    ],
    "code": 1
}
```

**Response** (Error):
```json
{
    "msg": "Data Not found",
    "code": 2
}
```

---

## Database Structure

### Connection Table (Inferred)

**Columns**:
- `id`: Connection identifier
- `user_id`: Foreign key to people (requester)
- `target_user_id`: Foreign key to people (target)
- `status`: Connection status (1 = successful, 2 = unsuccessful)
- `created_at`: Connection timestamp
- `type`: Connection type (1 = successful, 2 = unsuccessful)

---

## Query Patterns

### Connection Statistics by Date

```sql
SELECT 
    date(created_at) as date,
    count(*) as count,
    status as type
FROM connection
WHERE created_at >= current_date - interval '10 days'
GROUP BY date(created_at), status
ORDER BY date(created_at) DESC
```

### Successful Connections

```sql
SELECT 
    date(created_at) as date,
    count(*) as count
FROM connection
WHERE status = 1
AND created_at >= current_date - interval '10 days'
GROUP BY date(created_at)
ORDER BY date(created_at) DESC
```

### Unsuccessful Connections

```sql
SELECT 
    date(created_at) as date,
    count(*) as count
FROM connection
WHERE status = 2
AND created_at >= current_date - interval '10 days'
GROUP BY date(created_at)
ORDER BY date(created_at) DESC
```

---

## Connection Types

- **Type 1**: Successful connection
  - Connection request accepted
  - Users are now connected

- **Type 2**: Unsuccessful connection
  - Connection request rejected
  - Connection request expired
  - Connection request cancelled

---

## Frontend Integration

### Network Analytics Dashboard

Displays:
- Connection trends chart (line chart)
- Successful vs unsuccessful connections
- Date-wise statistics
- Connection success rate

### Chart Display

Uses Chart.js to visualize:
- Line chart showing connection trends
- Separate lines for successful and unsuccessful
- Last 10 days of data
- Real-time or periodic updates

---

## Data Processing

### Connection Statistics

1. Query connections for last 10 days
2. Group by date and type
3. Separate successful and unsuccessful
4. Return structured JSON
5. Frontend processes for chart display

### Date Calculation

```javascript
var js_date = new Date();
for (tuple in data) {
    var new_date = new Date(data[tuple].date);
    var Difference_In_Time = js_date.getTime() - new_date.getTime();
    var Difference_In_Days = parseInt(Difference_In_Time / (1000 * 3600 * 24));
    // Map to array position
}
```

---

## Analytics Metrics

1. **Total Connections**: Sum of successful and unsuccessful
2. **Success Rate**: Percentage of successful connections
3. **Trend Analysis**: Connection trends over time
4. **Peak Days**: Days with most connections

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

1. **Network Growth**: Track network growth over time
2. **Connection Quality**: Monitor success rate
3. **User Engagement**: Analyze connection patterns
4. **Trend Analysis**: Identify peak connection periods

---

## Testing

### Test Connection Statistics

```bash
curl http://localhost:8000/connection_date_wise \
  -H "Cookie: session=your_session"
```

---

## Related Documentation

- [Main README](../../README.md)
- [API Documentation](../../docs/API.md)
- [Database Documentation](../../docs/DATABASE.md)
- [Frontend Documentation](../../docs/FRONTEND.md)

