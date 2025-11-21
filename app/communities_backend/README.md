# Community Management Module

Community creation, management, and member tracking functionality.

---

## Overview

This module handles community-related operations including viewing communities, community details, and chat functionality.

---

## Components

### Files

- **`communities_controller.py`**: Route handlers for community endpoints
- **`communities_modal.py`**: Business logic and database operations

---

## Features

1. **Community Listing**: View all communities
2. **Community Details**: View specific community information
3. **Community Chat**: Retrieve community chat messages
4. **Member Tracking**: Track community members

---

## API Endpoints

### GET /community

Get all communities list page.

**Response**: HTML template with:
- List of all communities
- Community information (name, photo, about, member count)
- Username from session

---

### GET /community/<id>

Get specific community details page.

**Parameters**:
- `id`: Community ID

**Response**: HTML template with:
- Community details
- Member list
- Community statistics
- Chat interface

---

### POST /community_chat

Get community chat messages.

**Request**:
```json
{
    "id": "community-id",
    "from_date": "2024-01-01T00:00:00"  // Optional, defaults to now()
}
```

**Response** (Success):
```json
{
    "data": [
        {
            "id": 1,
            "user_id": "uuid",
            "user_name": "John Doe",
            "message": "Hello community!",
            "created_at": "2024-01-01T10:00:00"
        }
    ],
    "code": 1
}
```

**Query Logic**:
- If `from_date` provided: Get messages from that date
- If not provided: Get recent messages (defaults to now())

---

## Database Structure

### Community Table (Inferred)

**Columns**:
- `id`: Community identifier
- `name`: Community name
- `profile_photo`: Profile photo URL
- `about`: Community description
- `created_at`: Creation timestamp

### Community Member Table (Inferred)

**Columns**:
- `community_id`: Foreign key to community
- `user_id`: Foreign key to people
- `joined_at`: Join timestamp

### Community Chat Table (Inferred)

**Columns**:
- `id`: Message identifier
- `community_id`: Foreign key to community
- `user_id`: Foreign key to people
- `message`: Message text
- `created_at`: Message timestamp

---

## Data Flow

### Community Listing

```
1. Query all communities
   │
   ▼
2. Join with member counts
   │
   ▼
3. Sort by member count (top communities)
   │
   ▼
4. Return to template
```

### Community Details

```
1. Query community by ID
   │
   ▼
2. Get community members
   │
   ▼
3. Get community statistics
   │
   ▼
4. Return to template
```

### Community Chat

```
1. Receive request with community ID
   │
   ▼
2. Query messages from date (or now)
   │
   ▼
3. Join with user information
   │
   ▼
4. Return JSON response
```

---

## Frontend Integration

### Community List Display

Displays communities with:
- Profile photo
- Name
- About description
- Member count
- Link to details

### Community Details Page

Shows:
- Full community information
- Member list
- Chat interface
- Community statistics

### Chat Interface

Real-time or near-real-time chat display:
- Message history
- User information
- Timestamps
- Pagination or infinite scroll

---

## Query Patterns

### Top Communities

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

### Community Chat Messages

```sql
SELECT 
    chat.id,
    chat.message,
    chat.created_at,
    people.first_name,
    people.last_name
FROM community_chat chat
JOIN people ON chat.user_id = people.id
WHERE chat.community_id = %s
AND chat.created_at >= %s
ORDER BY chat.created_at DESC
```

---

## Error Handling

Standard response format:
```json
{
    "code": 1,  // 1 = success, 2 = error
    "data": {...},
    "msg": "..."  // Error message if code != 1
}
```

---

## Related Documentation

- [Main README](../../README.md)
- [API Documentation](../../docs/API.md)
- [Database Documentation](../../docs/DATABASE.md)

