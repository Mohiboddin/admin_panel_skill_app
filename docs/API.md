# API Documentation

Complete reference for all API endpoints in the Skiller Admin Dashboard.

---

## Table of Contents

1. [Authentication Endpoints](#authentication-endpoints)
2. [Dashboard Endpoints](#dashboard-endpoints)
3. [User Management Endpoints](#user-management-endpoints)
4. [Community Endpoints](#community-endpoints)
5. [Skill Management Endpoints](#skill-management-endpoints)
6. [Network Endpoints](#network-endpoints)
7. [Authority Management Endpoints](#authority-management-endpoints)
8. [Usage Statistics Endpoints](#usage-statistics-endpoints)
9. [System Endpoints](#system-endpoints)
10. [Response Format](#response-format)

---

## Authentication Endpoints

### POST /login

User authentication endpoint.

**Request**:
```json
{
    "email": "user@example.com",
    "password": "password123"
}
```

**Response** (Success):
```json
{
    "msg": "Successfully Loged in",
    "code": 1
}
```

**Response** (Error):
```json
{
    "message": "Invalid Username Or password",
    "code": 2
}
```

**Status Codes**: 200

---

### GET /login

Render login page.

**Response**: HTML template

---

### GET /logout

Logout user and clear session.

**Response**: Redirect to `/login`

---

### POST /forgotpassword

Request password reset OTP.

**Request**:
```json
{
    "email": "user@example.com"
}
```

**Response** (Success):
```json
{
    "message": "Enter the OTP",
    "otp": 1234,
    "code": 1
}
```

**Response** (OTP Already Exists):
```json
{
    "message": "OTP already exist",
    "otp": 1234,
    "code": 4
}
```

**Response** (User Not Found):
```json
{
    "message": "user dosent exist",
    "code": 2
}
```

**Status Codes**: 200

---

### POST /otpverify

Verify OTP for password reset.

**Request**:
```json
{
    "email": "user@example.com",
    "otp": "1234"
}
```

**Response** (Success):
```json
{
    "message": "proceed for change password",
    "code": 1
}
```

**Response** (Error):
```json
{
    "message": "wrong OTP Or the 2 min time limit Exceed",
    "code": 2
}
```

**Status Codes**: 200

---

### POST /recovery

Reset password after OTP verification.

**Request**:
```json
{
    "password": "newpassword123",
    "confirm_password": "newpassword123"
}
```

**Note**: Requires session with email from OTP verification.

**Response** (Success):
```json
{
    "message": "Password Updated",
    "code": 1
}
```

**Response** (Error):
```json
{
    "message": "Invalid request-no session",
    "code": 2
}
```

**Status Codes**: 200

---

## Dashboard Endpoints

### GET /admin

Render admin dashboard page.

**Authentication**: Required (`@login_required`)

**Response**: HTML template with dashboard data

---

### GET /admin_engagement

Get user engagement statistics (posts, comments, likes) for the last 7 days.

**Authentication**: Required

**Response** (Success):
```json
{
    "data": {
        "like": [
            {"date": "2024-01-01", "count": 10},
            {"date": "2024-01-02", "count": 15}
        ],
        "post": [
            {"date": "2024-01-01", "count": 5},
            {"date": "2024-01-02", "count": 8}
        ],
        "comment": [
            {"date": "2024-01-01", "count": 20},
            {"date": "2024-01-02", "count": 25}
        ]
    },
    "code": 1
}
```

**Status Codes**: 200

---

### GET /admin_user_count

Get total user count by role.

**Authentication**: Required

**Response** (Success):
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

**Status Codes**: 200

---

### GET /admin_user_live

Get live user count for the last 12 intervals (6 minutes, 30-second intervals).

**Authentication**: Required

**Response** (Success):
```json
{
    "data": {
        "one": 5,
        "two": 6,
        "three": 7,
        "four": 8,
        "five": 9,
        "six": 10,
        "seven": 11,
        "eight": 12,
        "nine": 13,
        "ten": 14,
        "eleven": 15,
        "twelve": 16
    },
    "code": 1
}
```

**Status Codes**: 200

---

### GET /admin_user_live_single_interval

Get live user count for the most recent 30-second interval.

**Authentication**: Required

**Response** (Success):
```json
{
    "data": {
        "one": 5
    },
    "code": 1
}
```

**Status Codes**: 200

**Usage**: Used for real-time chart updates via polling.

---

## User Management Endpoints

### GET /user

Render user management page.

**Authentication**: Required

**Response**: HTML template

---

### GET /download_csv

Download CSV template for bulk user upload.

**Authentication**: Required

**Response**: CSV file download

**Content**: CSV template with headers and instructions

---

### POST /users_add

Add multiple users from Excel file (asynchronous).

**Authentication**: Required

**Request**:
```json
{
    "file_path": "/path/to/excel/file.xlsx"
}
```

**Response** (Success):
```json
{
    "msg": "users are being added",
    "code": 1
}
```

**Status Codes**: 200

**Note**: Uses Celery task for asynchronous processing.

---

### POST /user_add

Add a single user.

**Authentication**: Required

**Request**:
```json
{
    "name": "John Doe",
    "email": "john@example.com",
    "institution_id": "INST001",
    "user_type": 4
}
```

**Response** (Success):
```json
{
    "msg": "user added sccessfully",
    "code": 1
}
```

**Response** (Error):
```json
{
    "msg": "something went wrong",
    "code": 2
}
```

**Status Codes**: 200

---

### GET /fetch_user_count

Get user count statistics.

**Authentication**: Required

**Response**:
```json
{
    "staff": 10,
    "alumni": 50,
    "student": 200,
    "total_users": 260,
    "code": 1
}
```

**Status Codes**: 200

---

### POST /search_all_users

Search users by branches/filters.

**Authentication**: Required

**Request**:
```json
{
    "branches": [1, 2, 3],
    "search_term": "john",
    "page": 1,
    "limit": 20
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
            "role": 4
        }
    ],
    "code": 1
}
```

**Status Codes**: 200

---

### POST /search_users_by_prefix

Search users by name prefix.

**Authentication**: Required

**Request**:
```json
{
    "branches": [1, 2, 3],
    "prefix": "jo"
}
```

**Response** (Success):
```json
{
    "data": [
        {
            "id": "uuid",
            "name": "John Doe",
            "email": "john@example.com"
        }
    ],
    "code": 1
}
```

**Status Codes**: 200

---

### POST /user_update

Update user information.

**Authentication**: Required

**Request**:
```json
{
    "id": "user-uuid",
    "name": "John Doe Updated",
    "email": "john.updated@example.com"
}
```

**Response** (Success):
```json
{
    "msg": "user updated",
    "code": 1
}
```

**Status Codes**: 200

---

### POST /delete_user

Delete a user.

**Authentication**: Required

**Request**:
```json
{
    "id": "user-uuid"
}
```

**Response** (Success):
```json
{
    "msg": "user deleted",
    "code": 1
}
```

**Status Codes**: 200

---

### POST /deactivate_user

Deactivate a user account.

**Authentication**: Required

**Request**:
```json
{
    "id": "user-uuid"
}
```

**Response** (Success):
```json
{
    "msg": "user deactivated",
    "code": 1
}
```

**Status Codes**: 200

---

### POST /reactivate_user

Reactivate a deactivated user account.

**Authentication**: Required

**Request**:
```json
{
    "id": "user-uuid"
}
```

**Response** (Success):
```json
{
    "msg": "user reactivaeted",
    "code": 1
}
```

**Status Codes**: 200

---

### GET /userprofile/<id>

Get user profile page.

**Authentication**: Required

**Parameters**:
- `id` (path): User UUID

**Response**: HTML template with user profile data

---

### GET /myprofile

Get current logged-in user's profile.

**Authentication**: Required

**Response**: HTML template with user profile data

---

## Community Endpoints

### GET /community

Get all communities list page.

**Authentication**: Required

**Response**: HTML template with communities list

---

### GET /community/<id>

Get specific community details page.

**Authentication**: Required

**Parameters**:
- `id` (path): Community ID

**Response**: HTML template with community details

---

### POST /community_chat

Get community chat messages.

**Authentication**: Required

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
            "message": "Hello community!",
            "created_at": "2024-01-01T10:00:00"
        }
    ],
    "code": 1
}
```

**Status Codes**: 200

---

## Skill Management Endpoints

### GET /skilldata

Render skill management page.

**Authentication**: Required

**Response**: HTML template

---

### POST /search_users_by_skill

Search users by skill.

**Authentication**: Required

**Request**:
```json
{
    "branches": [1, 2, 3],
    "skill": "Python",
    "level": "intermediate"
}
```

**Response** (Success):
```json
{
    "data": [
        {
            "id": "uuid",
            "name": "John Doe",
            "skill": "Python",
            "level": "intermediate"
        }
    ],
    "code": 1
}
```

**Status Codes**: 200

---

### GET /fetch_skill_count

Get skill count statistics on campus.

**Authentication**: Required

**Response** (Success):
```json
{
    "data": {
        "Python": 50,
        "JavaScript": 40,
        "Java": 30
    },
    "code": 1
}
```

**Status Codes**: 200

---

## Network Endpoints

### GET /network

Render network analytics page.

**Authentication**: Required

**Response**: HTML template

---

### GET /connection_date_wise

Get connection statistics by date (last 10 days).

**Authentication**: Required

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

**Status Codes**: 200

---

## Authority Management Endpoints

### GET /authority

Render authority/hierarchy management page.

**Authentication**: Required

**Response**: HTML template

---

### POST /authority

Get hierarchy tree structure.

**Authentication**: Required

**Response** (Success):
```json
{
    "data": {
        "id": 1,
        "path": "AIKTC",
        "children": [
            {
                "id": 2,
                "path": "AIKTC.Engineering",
                "children": [...]
            }
        ]
    },
    "code": 1
}
```

**Status Codes**: 200

---

### POST /authority_add_parent

Add a new parent node to hierarchy.

**Authentication**: Required

**Request**:
```json
{
    "path": "AIKTC"
}
```

**Response** (Success):
```json
{
    "id": 1,
    "code": 1
}
```

**Status Codes**: 200

---

### POST /authority_add_child

Add a new child node to hierarchy.

**Authentication**: Required

**Request**:
```json
{
    "path": "AIKTC.Engineering"
}
```

**Response** (Success):
```json
{
    "id": 2,
    "code": 1
}
```

**Status Codes**: 200

---

### POST /authority_update_node_name

Update a node name in hierarchy.

**Authentication**: Required

**Request**:
```json
{
    "update_node_id": 1,
    "path": "AIKTC",
    "new_path": "AIKTC_Updated",
    "length": 1
}
```

**Response** (Success):
```json
{
    "msg": "node name updated",
    "code": 1
}
```

**Status Codes**: 200

---

### POST /authority_delete_node

Delete a node from hierarchy.

**Authentication**: Required

**Request**:
```json
{
    "id": 1,
    "path": "AIKTC",
    "length": 1
}
```

**Response** (Success):
```json
{
    "msg": "deleted",
    "code": 1
}
```

**Response** (Error):
```json
{
    "msg": "cannot delete",
    "code": 2
}
```

**Status Codes**: 200

---

## Usage Statistics Endpoints

### GET /usage

Render usage statistics page.

**Authentication**: Required

**Response**: HTML template with usage data

---

## System Endpoints

### GET /

Render home/show page.

**Response**: HTML template

---

### POST /enter_user

Track user entry (for live user tracking).

**Request**:
```json
{
    "id": "session-id"
}
```

**Response** (Success):
```json
{
    "messsage": "User added",
    "code": 1
}
```

**Status Codes**: 200

---

### POST /exit_user

Track user exit (for live user tracking).

**Request**:
```json
{
    "id": "session-id"
}
```

**Response** (Success):
```json
{
    "messsage": "user exited",
    "code": 1
}
```

**Status Codes**: 200

---

### GET /testing_celery

Test Celery integration.

**Response**: "celery working"

**Status Codes**: 200

---

### GET /testing_mail

Test email functionality.

**Response**: "Success"

**Status Codes**: 200

---

## Response Format

### Standard Response Structure

All API endpoints return JSON responses with the following structure:

```json
{
    "code": 1,           // Status code: 1 = success, 2+ = error
    "data": {...},       // Response data (optional)
    "msg": "...",        // Message (optional)
    "message": "..."     // Alternative message field
}
```

### Response Codes

- **1**: Success
- **2**: Error (user error, validation error, not found)
- **3**: Server error
- **4**: Business logic error (e.g., OTP already exists)

### HTTP Status Codes

- **200**: Request processed (success or error)
- **302**: Redirect (logout)
- **401**: Unauthorized (if authentication fails)
- **500**: Internal server error

---

## Authentication

Most endpoints require authentication via the `@login_required` decorator.

### Session Management

The application uses Flask sessions for authentication:

```python
session["email"] = email
session["username"] = username
session["logged_in"] = True
```

### Authentication Header

For API-only access (if implemented), use:
```
Authorization: Bearer <token>
```

---

## Error Handling

### Standard Error Response

```json
{
    "msg": "Error message",
    "code": 2
}
```

### Common Error Scenarios

1. **Invalid Credentials**: `code: 2`
2. **Not Found**: `code: 2`
3. **Validation Error**: `code: 2`
4. **Server Error**: `code: 3`
5. **Business Logic Error**: `code: 4`

---

## Rate Limiting

Currently, no rate limiting is implemented. Consider implementing for production.

---

## CORS

CORS is enabled for all origins:

```python
from flask_cors import CORS
CORS(app)
```

---

## Best Practices

1. **Always check response code** before processing data
2. **Handle errors gracefully** with user-friendly messages
3. **Validate input** on both client and server
4. **Use HTTPS** in production
5. **Implement rate limiting** for public endpoints
6. **Log errors** for debugging
7. **Use proper HTTP status codes**

---

## Examples

### JavaScript Fetch Example

```javascript
fetch('/admin_engagement', {
    method: 'GET',
    headers: {
        "content-type": "application/json ;charset=utf-8",
    }
})
.then(response => response.json())
.then(data => {
    if(data["code"]==1) {
        // Process data
        console.log(data["data"]);
    } else {
        // Handle error
        console.error(data["msg"]);
    }
})
.catch(error => {
    console.error('Network error:', error);
});
```

### Python Requests Example

```python
import requests

response = requests.post('http://localhost:8000/login', json={
    'email': 'user@example.com',
    'password': 'password123'
})

data = response.json()
if data['code'] == 1:
    print('Login successful')
else:
    print(f'Error: {data["message"]}')
```

---

**Related Documentation**:
- [Frontend Documentation](FRONTEND.md) - AJAX implementation
- [Architecture Documentation](ARCHITECTURE.md) - System architecture
- [Database Documentation](DATABASE.md) - Database schema

