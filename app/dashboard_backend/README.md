# Dashboard Module

Real-time analytics and dashboard functionality for the Skiller Admin Dashboard.

---

## Overview

This module provides comprehensive analytics including user engagement metrics, live user tracking, and statistical visualizations.

---

## Components

### Files

- **`dashboard_controller.py`**: Route handlers for dashboard endpoints
- **`dashboard_modal.py`**: Business logic and data aggregation

---

## Features

1. **User Engagement Analytics**: Posts, comments, and likes statistics
2. **User Count Statistics**: Total users by role
3. **Live User Tracking**: Real-time active user monitoring
4. **Top Communities**: Most popular communities
5. **Real-time Charts**: Dynamic chart updates via AJAX

---

## Data Sources

### User Engagement

Aggregates data from:
- **post** table: Post creation statistics
- **comment** table: Comment statistics
- **like** table: Like/reaction statistics

### User Counts

Aggregates from:
- **people** table: User counts by role

### Live Users

Tracks from:
- **user_live** table: Active user sessions

---

## API Endpoints

### GET /admin

Render dashboard page with top communities.

**Response**: HTML template with:
- Top 4 communities
- Username from session
- Active menu item

---

### GET /admin_engagement

Get user engagement data for last 7 days.

**Response**:
```json
{
    "data": {
        "like": [
            {"date": "2024-01-01", "count": 10}
        ],
        "post": [
            {"date": "2024-01-01", "count": 5}
        ],
        "comment": [
            {"date": "2024-01-01", "count": 20}
        ]
    },
    "code": 1
}
```

**Query Logic**:
```sql
SELECT date(created_at) as day, count(*) 
FROM "likes" 
WHERE created_at > current_date - interval '7 days' 
GROUP BY day 
ORDER BY day
```

---

### GET /admin_user_count

Get total user count by role.

**Response**:
```json
{
    "data": {
        "staff": 10,
        "alumni": 50,
        "student": 200,
        "total_users": 260
    },
    "code": 1
}
```

**Query Logic**:
```sql
SELECT role, count(*) 
FROM people 
GROUP BY role 
ORDER BY role
```

---

### GET /admin_user_live

Get live user count for last 12 intervals (6 minutes total, 30-second intervals).

**Response**:
```json
{
    "data": {
        "one": 5,      // Most recent 30 seconds
        "two": 6,      // 30-60 seconds ago
        "three": 7,    // 60-90 seconds ago
        // ... up to twelve
    },
    "code": 1
}
```

**Query Logic**: Complex UNION query checking:
- Users who entered in the interval
- Users who updated in the interval
- Users who entered before and are still active

---

### GET /admin_user_live_single_interval

Get live user count for most recent 30-second interval.

**Response**:
```json
{
    "data": {
        "one": 5
    },
    "code": 1
}
```

**Usage**: Used for real-time chart updates via polling (every 30 seconds).

---

## Frontend Integration

### Chart Types

1. **Bar Chart**: User engagement (posts, comments, likes) by day
2. **Pie/Donut Chart**: User count by role
3. **Line Chart**: Live user count over time (real-time updates)

### Real-time Updates

The dashboard uses polling to update charts:

```javascript
// Initial load
fetch('/admin_user_live')
    .then(response => response.json())
    .then(data => {
        line_chart_display_1st_time(data["data"]);
    });

// Poll every 30 seconds
setInterval(() => {
    fetch('/admin_user_live_single_interval')
        .then(response => response.json())
        .then(data => {
            line_chart_display_2nd_time(data["data"]);
        });
}, 30000);
```

### Data Shifting

For real-time line charts, data is shifted to show latest values:

```javascript
// Shift array: remove first, add new at end
array_data.push.apply(array_data, array_data.splice(0,1));
array_data[11] = data.one;  // Update last position
```

---

## Top Communities

### Function: `top_community()`

Retrieves top 4 communities by member count.

**Query**:
```sql
SELECT 
    community.name, 
    community.profile_photo, 
    community.about, 
    count(*) as total_member, 
    community.id 
FROM community_member 
JOIN community ON community_member.community_id = community.id 
GROUP BY community.id 
ORDER BY total_member DESC 
LIMIT 4
```

**Returns**: List of community objects with:
- Name
- Profile photo URL
- About description
- Total member count
- Community ID

---

## Data Processing

### Engagement Data Processing

1. Query posts, comments, likes separately
2. Group by date
3. Return as structured JSON
4. Frontend processes for chart display

### User Count Processing

1. Query users grouped by role
2. Map role IDs to names (2=Staff, 3=Alumni, 4=Student)
3. Calculate total
4. Return structured JSON

### Live User Processing

1. Complex query checking multiple conditions:
   - Users who entered in interval
   - Users who updated in interval
   - Users still active from before interval
2. Aggregate counts for each 30-second interval
3. Return as structured JSON with interval labels

---

## Performance Considerations

1. **Query Optimization**: Indexes on `created_at` columns
2. **Caching**: Consider caching for engagement data
3. **Polling Frequency**: 30 seconds balances real-time feel vs. server load
4. **Data Aggregation**: Pre-aggregate statistics if needed

---

## Chart Libraries

Uses **Chart.js** for visualizations:

- Bar charts for engagement
- Donut charts for user distribution
- Line charts for real-time data

---

## Error Handling

All endpoints return standard response format:

```json
{
    "code": 1,  // 1 = success, 2+ = error
    "data": {...},
    "msg": "..."  // Error message if code != 1
}
```

---

## Testing

### Test Engagement Endpoint

```bash
curl http://localhost:8000/admin_engagement \
  -H "Cookie: session=your_session_cookie"
```

### Test User Count

```bash
curl http://localhost:8000/admin_user_count \
  -H "Cookie: session=your_session_cookie"
```

---

## Related Documentation

- [Main README](../../README.md)
- [API Documentation](../../docs/API.md)
- [Frontend Documentation](../../docs/FRONTEND.md)
- [Architecture Documentation](../../docs/ARCHITECTURE.md)

