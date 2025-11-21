# Frontend Documentation

## AJAX and Asynchronous Requests

This document explains how the frontend communicates with the backend using AJAX (Asynchronous JavaScript and XML) requests, enabling dynamic content updates without page refreshes.

---

## Table of Contents

1. [AJAX Overview](#ajax-overview)
2. [Fetch API Usage](#fetch-api-usage)
3. [Asynchronous Patterns](#asynchronous-patterns)
4. [Real-time Updates](#real-time-updates)
5. [Error Handling](#error-handling)
6. [Frontend-Backend Communication](#frontend-backend-communication)
7. [JavaScript Modules](#javascript-modules)

---

## AJAX Overview

### What is AJAX?

AJAX (Asynchronous JavaScript and XML) allows web pages to update asynchronously by exchanging data with a server behind the scenes. This means:

- **No Page Refresh**: Content updates without reloading the page
- **Better User Experience**: Faster, smoother interactions
- **Reduced Server Load**: Only necessary data is transferred
- **Real-time Updates**: Data can be fetched and updated continuously

### Technologies Used

1. **Fetch API**: Modern JavaScript API for HTTP requests
2. **jQuery**: DOM manipulation and utilities (legacy support)
3. **Promises**: Handle asynchronous operations
4. **JSON**: Data exchange format

---

## Fetch API Usage

### Basic Fetch Request

The application primarily uses the **Fetch API** for AJAX requests:

```javascript
fetch('/admin_engagement', {
    method: 'GET',
    headers: {
        "content-type": "application/json ;charset=utf-8",
    }
})
.then(response => response.json())
.then(data => {
    console.log('Success:', data);
    if(data["code"]==1)
        bar_chart_display(data["data"])
    else
        {
            $(document).Toasts('create', {
                class: 'bg-warning',
                title: 'Warning',
                body: 'Something went wrong'
            })
        }
})
.catch((error) => {
    console.error('Error:', error);
});
```

### Fetch Request Components

#### 1. URL Endpoint
```javascript
fetch('/admin_engagement', ...)
```
- Relative URL to Flask route
- Can be absolute URL for external APIs

#### 2. Request Options
```javascript
{
    method: 'GET',  // HTTP method: GET, POST, PUT, DELETE
    headers: {
        "content-type": "application/json ;charset=utf-8",
    },
    body: JSON.stringify(data)  // For POST/PUT requests
}
```

#### 3. Response Handling
```javascript
.then(response => response.json())  // Parse JSON response
.then(data => { ... })              // Process data
.catch(error => { ... })            // Handle errors
```

---

## Asynchronous Patterns

### 1. Promise Chain Pattern

Most common pattern in the application:

```javascript
fetch('/endpoint', options)
    .then(response => response.json())
    .then(data => {
        // Handle success
        processData(data);
    })
    .catch(error => {
        // Handle error
        console.error('Error:', error);
    });
```

### 2. Multiple Sequential Requests

```javascript
// First request
fetch('/admin_engagement')
    .then(response => response.json())
    .then(data => {
        bar_chart_display(data["data"]);
        
        // Second request after first completes
        return fetch('/admin_user_count');
    })
    .then(response => response.json())
    .then(data => {
        pie_chart_display(data["data"]);
    })
    .catch(error => {
        console.error('Error:', error);
    });
```

### 3. Parallel Requests

```javascript
// Execute multiple requests simultaneously
Promise.all([
    fetch('/admin_engagement').then(r => r.json()),
    fetch('/admin_user_count').then(r => r.json()),
    fetch('/admin_user_live').then(r => r.json())
])
.then(([engagement, userCount, userLive]) => {
    // All requests completed
    bar_chart_display(engagement["data"]);
    pie_chart_display(userCount["data"]);
    line_chart_display_1st_time(userLive["data"]);
})
.catch(error => {
    console.error('Error:', error);
});
```

---

## Real-time Updates

### Polling Pattern

The application uses **polling** to update data at regular intervals:

#### Example: Live User Count Updates

```javascript
// Initial data fetch
fetch('/admin_user_live')
    .then(response => response.json())
    .then(data => {
        if(data["code"]==1)
            line_chart_display_1st_time(data["data"])
    });

// Set up polling interval
setInterval(line_chart_set_timer, 30000);  // Every 30 seconds

function line_chart_set_timer(){
    fetch('/admin_user_live_single_interval')
        .then(response => response.json())
        .then(data => {
            if(data["code"]==1)
                line_chart_display_2nd_time(data["data"])
        })
        .catch((error) => {
            console.error('Error:', error);
        });
}
```

**Flow**:
1. Initial data fetch on page load
2. Set interval timer (30 seconds)
3. Fetch latest data at each interval
4. Update chart with new data
5. Repeat indefinitely

### Data Shifting Pattern

For real-time charts, data is shifted to show latest values:

```javascript
function line_chart_display_2nd_time(data){
    // Shift array: remove first element, add new at end
    array_data.push.apply(array_data, array_data.splice(0,1));
    array_data[11] = data.one;  // Update last position
    plot_line_chart_realtime(array_data);
}
```

This creates a "sliding window" effect showing the last 12 data points.

---

## Error Handling

### Standard Error Handling Pattern

```javascript
fetch('/endpoint')
    .then(response => response.json())
    .then(data => {
        if(data["code"]==1) {
            // Success
            processData(data["data"]);
        } else {
            // Business logic error
            $(document).Toasts('create', {
                class: 'bg-warning',
                title: 'Warning',
                body: 'Something went wrong'
            });
        }
    })
    .catch((error) => {
        // Network or parsing error
        console.error('Error:', error);
        $(document).Toasts('create', {
            class: 'bg-danger',
            title: 'Error',
            body: 'Network error occurred'
        });
    });
```

### Response Code Handling

The application uses a standard response format:

```javascript
{
    "code": 1,      // 1 = success, 2+ = error
    "data": {...},  // Response data
    "message": "..." // Optional message
}
```

**Code Values**:
- `1`: Success
- `2`: User error (e.g., invalid credentials)
- `3`: Server error
- `4`: Business logic error

---

## Frontend-Backend Communication

### Request Flow

```
┌──────────────┐                    ┌──────────────┐
│   Frontend   │                    │    Backend   │
│  (Browser)   │                    │   (Flask)    │
└──────┬───────┘                    └──────┬───────┘
       │                                    │
       │  1. User Action                    │
       │  (click, form submit)              │
       │                                    │
       │  2. JavaScript Event Handler        │
       │  (event listener)                  │
       │                                    │
       │  3. Fetch Request                 │
       │  fetch('/endpoint', {...})        │
       │───────────────────────────────────▶│
       │                                    │
       │                                    │  4. Route Handler
       │                                    │  @app.route(...)
       │                                    │
       │                                    │  5. Business Logic
       │                                    │  (controller → model)
       │                                    │
       │                                    │  6. Database Query
       │                                    │  (PostgreSQL)
       │                                    │
       │                                    │  7. JSON Response
       │                                    │  {"code": 1, "data": {...}}
       │◀───────────────────────────────────│
       │                                    │
       │  8. Process Response              │
       │  .then(data => {...})             │
       │                                    │
       │  9. Update UI                     │
       │  (DOM manipulation)                │
       │                                    │
```

### Example: Login Flow

**Frontend** (`app/static/js/login.js`):
```javascript
document.getElementById("signin").addEventListener("click", function(event){
    event.preventDefault();
    
    var email_val = document.getElementById("email").value;
    var password_val = document.getElementById("password").value;
    
    data = {
        "email": email_val,
        "password": password_val
    };
    
    fetch('/login', {
        method: 'POST',
        headers: {
            "content-type": "application/json ;charset=utf-8",
        },
        body: JSON.stringify(data)
    })
    .then(response => response.json())
    .then(data => {
        if(data["code"]==1)
            window.location.href = '/admin';
        else
            showErrorToast('Invalid Username or Password.');
    })
    .catch((error) => {
        console.error('Error:', error);
    });
});
```

**Backend** (`app/auth_backend/authentication_controller.py`):
```python
@app.route("/login", methods=["POST", "GET"])
def login():
    if request.method == "POST":
        json_data = request.get_json(force=True)
        email = json_data['email']
        password = json_data['password']
        
        username = authentication_modal.verify_user(email, password)
        
        if(username != ""):
            session["email"] = email
            session["username"] = username
            session["logged_in"] = True
            return {'msg': 'Successfully Loged in', 'code': 1}, 200
        else:
            return {'message': 'Invalid Username Or password', 'code': 2}, 200
```

---

## JavaScript Modules

### Module Structure

Each page has a corresponding JavaScript file:

```
app/static/js/
├── login.js              # Authentication
├── dashboard.js          # Dashboard analytics
├── user.js               # User management
├── community.js          # Community features
├── skills.js             # Skill management
├── network.js            # Network/connections
├── authority.js          # Authority management
├── usage.js              # Usage statistics
└── forgot_password.js    # Password recovery
```

### Module Pattern

Each module follows this pattern:

```javascript
$(function () {
    // Document ready - execute on page load
    
    // 1. Initial data fetch
    fetch('/endpoint', {
        method: 'GET',
        headers: {
            "content-type": "application/json ;charset=utf-8",
        }
    })
    .then(response => response.json())
    .then(data => {
        // Process data
    })
    .catch((error) => {
        console.error('Error:', error);
    });
    
    // 2. Event listeners
    document.getElementById("button").addEventListener("click", function(event){
        // Handle click
    });
    
    // 3. Helper functions
    function processData(data) {
        // Data processing logic
    }
});
```

---

## Common Patterns

### 1. Form Submission

```javascript
document.getElementById("form").addEventListener("submit", function(event){
    event.preventDefault();
    
    var formData = {
        "field1": document.getElementById("field1").value,
        "field2": document.getElementById("field2").value
    };
    
    fetch('/endpoint', {
        method: 'POST',
        headers: {
            "content-type": "application/json ;charset=utf-8",
        },
        body: JSON.stringify(formData)
    })
    .then(response => response.json())
    .then(data => {
        if(data["code"]==1) {
            showSuccessToast('Operation successful');
            // Reset form or redirect
        } else {
            showErrorToast(data["message"]);
        }
    });
});
```

### 2. Data Table Updates

```javascript
function loadTableData() {
    fetch('/table_data')
        .then(response => response.json())
        .then(data => {
            if(data["code"]==1) {
                updateTable(data["data"]);
            }
        });
}

function updateTable(rows) {
    var tbody = document.getElementById("table-body");
    tbody.innerHTML = "";
    
    rows.forEach(row => {
        var tr = document.createElement("tr");
        tr.innerHTML = `
            <td>${row.field1}</td>
            <td>${row.field2}</td>
        `;
        tbody.appendChild(tr);
    });
}
```

### 3. Chart Updates

```javascript
function updateChart(newData) {
    // Update chart data
    chart.data.datasets[0].data = newData;
    
    // Refresh chart
    chart.update({
        duration: 0  // No animation for real-time updates
    });
}
```

---

## Toast Notifications

The application uses AdminLTE toast notifications for user feedback:

```javascript
$(document).Toasts('create', {
    class: 'bg-success',    // bg-success, bg-warning, bg-danger, bg-info
    title: 'Success',
    body: 'Operation completed successfully'
});
```

**Toast Types**:
- `bg-success`: Success messages (green)
- `bg-warning`: Warning messages (yellow)
- `bg-danger`: Error messages (red)
- `bg-info`: Information messages (blue)

---

## Best Practices

1. **Error Handling**: Always handle errors in `.catch()`
2. **Response Validation**: Check response codes before processing
3. **Loading States**: Show loading indicators during requests
4. **User Feedback**: Use toasts for success/error messages
5. **Data Validation**: Validate data before sending requests
6. **Debouncing**: Debounce rapid requests (e.g., search)
7. **Caching**: Cache static data when appropriate
8. **Security**: Never send sensitive data in URLs

---

## Performance Optimization

### 1. Request Debouncing

```javascript
let timeoutId;
function debouncedRequest() {
    clearTimeout(timeoutId);
    timeoutId = setTimeout(() => {
        fetch('/endpoint').then(...);
    }, 300);
}
```

### 2. Request Cancellation

```javascript
const controller = new AbortController();

fetch('/endpoint', {
    signal: controller.signal
});

// Cancel if needed
controller.abort();
```

### 3. Parallel Requests

```javascript
// Instead of sequential
Promise.all([
    fetch('/endpoint1'),
    fetch('/endpoint2'),
    fetch('/endpoint3')
]).then(...);
```

---

## Summary

The frontend uses modern JavaScript patterns for asynchronous communication:

- ✅ **Fetch API** for HTTP requests
- ✅ **Promises** for async handling
- ✅ **Polling** for real-time updates
- ✅ **Error handling** with user feedback
- ✅ **Modular structure** for maintainability

This architecture enables:
- Dynamic content updates
- Real-time data visualization
- Smooth user experience
- Efficient data transfer

---

**Related Documentation**:
- [Architecture Documentation](ARCHITECTURE.md) - Event-driven architecture
- [API Documentation](API.md) - API endpoints
- [Dashboard Module](../app/dashboard_backend/README.md) - Dashboard implementation

