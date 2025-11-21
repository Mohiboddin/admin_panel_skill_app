# User Management Module

User CRUD operations and management functionality.

---

## Overview

This module handles all user-related operations including creation, updating, searching, and deletion of user accounts.

---

## Components

### Files

- **`user_controller.py`**: Route handlers for user endpoints
- **`user_modal.py`**: Business logic and database operations

---

## Features

1. **User Creation**: Single user and bulk user import
2. **User Search**: Search by name, prefix, branches
3. **User Updates**: Update user information
4. **User Deletion**: Soft delete and hard delete
5. **User Activation**: Activate/deactivate accounts
6. **User Profiles**: View user profile information
7. **CSV Export**: Download user data template

---

## API Endpoints

### GET /user

Render user management page.

---

### GET /download_csv

Download CSV template for bulk user upload.

**Response**: CSV file with format:
```csv
Note: (1). please don't modify the header of excel file.,,,
(2). The User type should be an integer: Staff-2 | Alumni-3 | Student-4,,,
(3). Start filling data from row number 5,,,
name,email,institution_id,user_type
```

---

### POST /users_add

Add multiple users from Excel file (asynchronous via Celery).

**Request**:
```json
{
    "file_path": "/path/to/file.xlsx"
}
```

**Response**:
```json
{
    "msg": "users are being added",
    "code": 1
}
```

**Note**: Uses Celery task for background processing.

---

### POST /user_add

Add a single user.

**Request**:
```json
{
    "name": "John Doe",
    "email": "john@example.com",
    "institution_id": "INST001",
    "user_type": 4
}
```

**Response**:
```json
{
    "msg": "user added sccessfully",
    "code": 1
}
```

---

### GET /fetch_user_count

Get user count statistics.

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

---

### POST /search_all_users

Search users with filters.

**Request**:
```json
{
    "branches": [1, 2, 3],
    "search_term": "john",
    "page": 1,
    "limit": 20
}
```

**Response**:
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

---

### POST /search_users_by_prefix

Search users by name prefix.

**Request**:
```json
{
    "branches": [1, 2, 3],
    "prefix": "jo"
}
```

**Response**:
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

---

### POST /user_update

Update user information.

**Request**:
```json
{
    "id": "user-uuid",
    "name": "John Doe Updated",
    "email": "john.updated@example.com"
}
```

**Response**:
```json
{
    "msg": "user updated",
    "code": 1
}
```

---

### POST /delete_user

Delete a user permanently.

**Request**:
```json
{
    "id": "user-uuid"
}
```

**Response**:
```json
{
    "msg": "user deleted",
    "code": 1
}
```

---

### POST /deactivate_user

Deactivate a user account.

**Request**:
```json
{
    "id": "user-uuid"
}
```

**Response**:
```json
{
    "msg": "user deactivated",
    "code": 1
}
```

---

### POST /reactivate_user

Reactivate a deactivated user.

**Request**:
```json
{
    "id": "user-uuid"
}
```

**Response**:
```json
{
    "msg": "user reactivaeted",
    "code": 1
}
```

---

### GET /userprofile/<id>

Get user profile page.

**Parameters**:
- `id`: User UUID

**Response**: HTML template with user profile data

---

### GET /myprofile

Get current logged-in user's profile.

**Response**: HTML template with user profile data

---

## Database Operations

### User Creation

1. Validate input data
2. Hash password (if provided)
3. Insert into `people` table
4. Set `belongs_to` array from branches
5. Return user ID

### User Search

Supports:
- Name search (full text)
- Prefix search
- Branch filtering (array matching)
- Role filtering
- Pagination

**Query Pattern**:
```sql
SELECT * FROM people 
WHERE role = %s 
AND %s = ANY(belongs_to)
AND (first_name ILIKE %s OR last_name ILIKE %s)
```

### User Update

Updates:
- Name fields
- Email
- Phone
- Role
- Belongs_to array
- Updated_at timestamp

### User Deletion

**Hard Delete**: Permanently removes user from database
**Soft Delete**: Sets `deleted_at` timestamp (if implemented)

---

## Bulk User Import

### Excel Format

Required columns:
- `name`: Full name
- `email`: Email address
- `institution_id`: Institution identifier
- `user_type`: Integer (2=Staff, 3=Alumni, 4=Student)

### Processing Flow

1. Read Excel file
2. Validate each row
3. Create user records
4. Handle errors gracefully
5. Return summary

**Celery Task**: `add_users_from_excel.delay()`

---

## Branch Filtering

Users can belong to multiple branches (hierarchy IDs):

```python
belongs_to = [1, 2, 3]  # Array of hierarchy IDs
```

**Query Pattern**:
```sql
SELECT * FROM people 
WHERE 1 = ANY(belongs_to) OR 2 = ANY(belongs_to)
```

---

## User Roles

Role mapping:
- `1`: Admin
- `2`: Professor/Staff
- `3`: Alumni
- `4`: Student

---

## Profile Information

Profile includes:
- Basic information (name, email, phone)
- Role and branches
- Profile photo
- Account status
- Activity statistics

---

## Error Handling

Standard response format:
```json
{
    "code": 1,  // 1 = success, 2 = error
    "msg": "...",
    "data": {...}
}
```

Common errors:
- Invalid user ID
- Duplicate email
- Validation errors
- Database errors

---

## Security Considerations

1. **Input Validation**: Validate all inputs
2. **SQL Injection**: Use parameterized queries
3. **Authorization**: Check user permissions
4. **Password Security**: Hash passwords properly
5. **Data Privacy**: Protect sensitive information

---

## Testing

### Test User Creation

```bash
curl -X POST http://localhost:8000/user_add \
  -H "Content-Type: application/json" \
  -H "Cookie: session=your_session" \
  -d '{
    "name": "Test User",
    "email": "test@example.com",
    "institution_id": "TEST001",
    "user_type": 4
  }'
```

### Test User Search

```bash
curl -X POST http://localhost:8000/search_all_users \
  -H "Content-Type: application/json" \
  -H "Cookie: session=your_session" \
  -d '{
    "branches": [1, 2],
    "search_term": "test"
  }'
```

---

## Related Documentation

- [Main README](../../README.md)
- [API Documentation](../../docs/API.md)
- [Database Documentation](../../docs/DATABASE.md)

