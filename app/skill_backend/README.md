# Skill Management Module

Skill tracking and user skill search functionality.

---

## Overview

This module handles skill-related operations including searching users by skills and retrieving skill statistics.

---

## Components

### Files

- **`skill_controller.py`**: Route handlers for skill endpoints
- **`skill_model.py`**: Business logic and database operations

---

## Features

1. **Skill-based User Search**: Find users by their skills
2. **Skill Statistics**: Get skill count on campus
3. **Skill Filtering**: Filter by skill level, branches

---

## API Endpoints

### GET /skilldata

Render skill management page.

**Response**: HTML template with skill search interface

---

### POST /search_users_by_skill

Search users by skill.

**Request**:
```json
{
    "branches": [1, 2, 3],
    "skill": "Python",
    "level": "intermediate"  // Optional
}
```

**Response** (Success):
```json
{
    "data": [
        {
            "id": "uuid",
            "name": "John Doe",
            "email": "john@example.com",
            "skill": "Python",
            "level": "intermediate",
            "experience": "2 years"
        }
    ],
    "code": 1
}
```

**Response** (Error):
```json
{
    "msg": "No users found",
    "code": 2
}
```

---

### GET /fetch_skill_count

Get skill count statistics on campus.

**Response** (Success):
```json
{
    "data": {
        "Python": 50,
        "JavaScript": 40,
        "Java": 30,
        "React": 25,
        "Node.js": 20
    },
    "code": 1
}
```

**Response** (Error):
```json
{
    "msg": "Error fetching skill count",
    "code": 2
}
```

---

## Database Structure

### Skill Table (Inferred)

**Columns**:
- `id`: Skill identifier
- `name`: Skill name (e.g., "Python", "JavaScript")
- `category`: Skill category (optional)

### User Skill Table (Inferred)

**Columns**:
- `user_id`: Foreign key to people
- `skill_id`: Foreign key to skill
- `level`: Skill level (beginner, intermediate, advanced, expert)
- `experience`: Years of experience or description
- `verified`: Whether skill is verified (optional)

---

## Query Patterns

### Search Users by Skill

```sql
SELECT 
    people.id,
    people.first_name,
    people.last_name,
    people.email,
    skill.name as skill_name,
    user_skill.level,
    user_skill.experience
FROM people
JOIN user_skill ON people.id = user_skill.user_id
JOIN skill ON user_skill.skill_id = skill.id
WHERE skill.name ILIKE %s
AND (%s = ANY(people.belongs_to) OR %s = ANY(people.belongs_to))
AND user_skill.level = %s  -- Optional
ORDER BY people.first_name
```

### Skill Count Statistics

```sql
SELECT 
    skill.name,
    count(*) as user_count
FROM user_skill
JOIN skill ON user_skill.skill_id = skill.id
GROUP BY skill.name
ORDER BY user_count DESC
```

---

## Skill Levels

Common skill levels:
- `beginner`: Basic knowledge
- `intermediate`: Moderate proficiency
- `advanced`: High proficiency
- `expert`: Expert level

---

## Branch Filtering

Users can be filtered by their branch/hierarchy:

```json
{
    "branches": [1, 2, 3]  // Array of hierarchy IDs
}
```

**Query Pattern**:
```sql
WHERE 1 = ANY(people.belongs_to) 
OR 2 = ANY(people.belongs_to)
OR 3 = ANY(people.belongs_to)
```

---

## Frontend Integration

### Skill Search Interface

- Skill input field
- Level dropdown (optional)
- Branch multi-select
- Search button
- Results table

### Skill Statistics Display

- Skill name
- User count
- Percentage of total users
- Visual representation (chart/graph)

---

## Data Processing

### User Search Results

1. Query users matching skill criteria
2. Join with skill and user information
3. Filter by branches if provided
4. Filter by level if provided
5. Return structured JSON

### Skill Count Processing

1. Count users per skill
2. Group by skill name
3. Sort by count (descending)
4. Return as dictionary/object

---

## Error Handling

Standard response format:
```json
{
    "code": 1,  // 1 = success, 2 = error
    "data": {...},
    "msg": "..."  // Error message if code != 2
}
```

---

## Use Cases

1. **Find Python Developers**: Search for users with Python skills
2. **Skill Distribution**: View which skills are most common
3. **Team Building**: Find team members with specific skills
4. **Analytics**: Analyze skill distribution across campus

---

## Testing

### Test Skill Search

```bash
curl -X POST http://localhost:8000/search_users_by_skill \
  -H "Content-Type: application/json" \
  -H "Cookie: session=your_session" \
  -d '{
    "branches": [1, 2],
    "skill": "Python",
    "level": "intermediate"
  }'
```

### Test Skill Count

```bash
curl http://localhost:8000/fetch_skill_count \
  -H "Cookie: session=your_session"
```

---

## Related Documentation

- [Main README](../../README.md)
- [API Documentation](../../docs/API.md)
- [Database Documentation](../../docs/DATABASE.md)

