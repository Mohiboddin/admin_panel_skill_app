# Authentication Module

Authentication and authorization system for the Skiller Admin Dashboard.

---

## Overview

This module handles user authentication, password management, and session management.

---

## Components

### Files

- **`authentication_controller.py`**: Route handlers for authentication endpoints
- **`authentication_modal.py`**: Business logic and database operations
- **`login_required.py`**: Decorator for protected routes

---

## Features

1. **User Login**: Email/password authentication
2. **Password Reset**: OTP-based password recovery
3. **Session Management**: Flask session-based authentication
4. **Password Hashing**: Bcrypt encryption
5. **OTP Verification**: Time-limited OTP for password reset

---

## Authentication Flow

### Login Flow

```
1. User submits credentials
   │
   ▼
2. Frontend sends POST /login
   │
   ▼
3. Backend verifies credentials
   │  - Check email exists
   │  - Verify password hash
   │
   ▼
4. Create session
   │  - Set session['email']
   │  - Set session['username']
   │  - Set session['logged_in'] = True
   │
   ▼
5. Return success response
   │
   ▼
6. Frontend redirects to /admin
```

### Password Reset Flow

```
1. User requests password reset
   │
   ▼
2. POST /forgotpassword
   │  - Verify email exists
   │  - Generate OTP
   │  - Send email with OTP
   │  - Store OTP in database
   │
   ▼
3. User enters OTP
   │
   ▼
4. POST /otpverify
   │  - Verify OTP
   │  - Check expiration
   │  - Set session['email']
   │
   ▼
5. User enters new password
   │
   ▼
6. POST /recovery
   │  - Hash new password
   │  - Update database
   │  - Clear session
```

---

## API Endpoints

### POST /login

Authenticate user.

**Request**:
```json
{
    "email": "user@example.com",
    "password": "password123"
}
```

**Response**:
```json
{
    "msg": "Successfully Loged in",
    "code": 1
}
```

### GET /logout

Logout user and clear session.

### POST /forgotpassword

Request password reset OTP.

### POST /otpverify

Verify OTP.

### POST /recovery

Reset password after OTP verification.

---

## Security Features

1. **Password Hashing**: Bcrypt with salt
2. **OTP Expiration**: 2-minute expiration
3. **Session Security**: Flask secret key
4. **Input Validation**: Email format validation

---

## Database Tables

- **people**: User accounts
- **otp**: Temporary OTP storage

---

## Usage

### Protecting Routes

```python
from app.auth_backend.login_required import login_required

@app.route("/protected")
@login_required
def protected_route():
    # Only accessible to logged-in users
    return render_template('protected.html')
```

### Accessing Session Data

```python
from flask import session

username = session.get('username')
email = session.get('email')
is_logged_in = session.get('logged_in', False)
```

---

## Password Hashing

Uses bcrypt for password hashing:

```python
import bcrypt

# Hash password
hashed = bcrypt.hashpw(password.encode('utf-8'), SECRET_KEY.encode('utf-8'))

# Verify password
is_valid = bcrypt.checkpw(password.encode('utf-8'), hashed_password.encode('utf-8'))
```

---

## Email Configuration

Email is sent via Flask-Mail:

```python
from flask_mail import Message

msg = Message('Subject', sender='admin@example.com', recipients=[email])
msg.body = 'Body text'
mail.send(msg)
```

---

## Error Handling

Common error codes:
- `code: 1`: Success
- `code: 2`: Invalid credentials/user not found
- `code: 3`: Server error
- `code: 4`: OTP already exists

---

## Testing

### Test Login

```bash
curl -X POST http://localhost:8000/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password"}'
```

### Test Password Reset

```bash
curl -X POST http://localhost:8000/forgotpassword \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com"}'
```

---

## Related Documentation

- [Main README](../../README.md)
- [API Documentation](../../docs/API.md)
- [Frontend Documentation](../../docs/FRONTEND.md)

