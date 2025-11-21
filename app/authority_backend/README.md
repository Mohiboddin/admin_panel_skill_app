# Authority Management Module

Hierarchical authority and organizational structure management.

---

## Overview

This module manages the hierarchical organizational structure using PostgreSQL's ltree extension for efficient tree operations.

---

## Components

### Files

- **`authority_controller.py`**: Route handlers for authority endpoints
- **`authority_modal.py`**: Business logic and ltree operations

---

## Features

1. **Hierarchical Structure**: Manage organizational hierarchy
2. **Tree Operations**: Add, update, delete nodes
3. **Path Management**: Handle ltree paths
4. **Parent-Child Relationships**: Manage tree relationships

---

## API Endpoints

### GET /authority

Render authority/hierarchy management page.

**Response**: HTML template with hierarchy tree interface

---

### POST /authority

Get hierarchy tree structure.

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
                "children": [
                    {
                        "id": 3,
                        "path": "AIKTC.Engineering.Computer",
                        "children": []
                    }
                ]
            }
        ]
    },
    "code": 1
}
```

---

### POST /authority_add_parent

Add a new parent node (root level).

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

---

### POST /authority_add_child

Add a new child node.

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

---

### POST /authority_update_node_name

Update a node name in hierarchy.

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

**Note**: Updates all descendant paths as well.

---

### POST /authority_delete_node

Delete a node from hierarchy.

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

**Note**: Deletes node and all descendants.

---

## Database Structure

### hierarchy Table

**Columns**:
- `id` (SERIAL PRIMARY KEY): Node identifier
- `path` (LTREE NOT NULL): Hierarchical path

**Index**:
- `path_gist_idx`: GiST index on `path` column

**Example Data**:
```
id | path
---|--------------------------
1  | AIKTC
2  | AIKTC.Engineering
3  | AIKTC.Engineering.Computer
4  | AIKTC.Engineering.Computer.FE
```

---

## ltree Operations

### Path Format

Paths use dot notation:
- `AIKTC`
- `AIKTC.Engineering`
- `AIKTC.Engineering.Computer`
- `AIKTC.Engineering.Computer.FE`

### Common Queries

**Find all descendants**:
```sql
SELECT * FROM hierarchy 
WHERE path <@ 'AIKTC.Engineering';
```

**Find all ancestors**:
```sql
SELECT * FROM hierarchy 
WHERE path @> 'AIKTC.Engineering.Computer';
```

**Find path depth**:
```sql
SELECT nlevel(path) as depth, path FROM hierarchy;
```

**Find siblings**:
```sql
SELECT * FROM hierarchy 
WHERE subpath(path, 0, -1) = 'AIKTC.Engineering';
```

---

## Operations

### Adding Parent Node

1. Validate path format
2. Check if path already exists
3. Insert into hierarchy table
4. Return new node ID

### Adding Child Node

1. Validate parent exists
2. Validate path format
3. Check if path already exists
4. Insert into hierarchy table
5. Return new node ID

### Updating Node Name

1. Get old path
2. Calculate new path
3. Update current node
4. Update all descendant paths
5. Return success

**Example**:
- Old: `AIKTC.Engineering`
- New: `AIKTC.Engineering_Updated`
- Updates: All paths starting with `AIKTC.Engineering`

### Deleting Node

1. Check if node exists
2. Delete node and all descendants
3. Return success

**Query**:
```sql
DELETE FROM hierarchy 
WHERE path <@ 'AIKTC.Engineering';
```

---

## Frontend Integration

### Tree Display

Uses tree visualization library (e.g., jsTree, D3.js):
- Expandable/collapsible nodes
- Drag and drop (optional)
- Context menu for operations
- Visual hierarchy

### Operations UI

- Add parent button
- Add child button
- Edit node button
- Delete node button
- Tree navigation

---

## Path Validation

### Valid Path Format

- Alphanumeric characters
- Underscores allowed
- Dots separate levels
- No spaces (or handle spaces)

**Examples**:
- ✅ `AIKTC`
- ✅ `AIKTC.Engineering`
- ✅ `AIKTC.Engineering.Computer`
- ❌ `AIKTC. Engineering` (space)
- ❌ `AIKTC..Engineering` (double dot)

---

## Error Handling

Standard response format:
```json
{
    "code": 1,  // 1 = success, 2 = error
    "id": 1,   // Node ID (for add operations)
    "msg": "..."  // Message
}
```

Common errors:
- Path already exists
- Invalid path format
- Parent not found
- Cannot delete (has children or in use)

---

## Use Cases

1. **Organizational Structure**: Manage institution hierarchy
2. **Department Management**: Add/remove departments
3. **Branch Management**: Manage academic branches
4. **User Assignment**: Assign users to branches

---

## Performance Considerations

1. **GiST Index**: Efficient tree queries
2. **Path Caching**: Cache tree structure
3. **Batch Operations**: Batch updates for large trees
4. **Lazy Loading**: Load tree nodes on demand

---

## Testing

### Test Add Parent

```bash
curl -X POST http://localhost:8000/authority_add_parent \
  -H "Content-Type: application/json" \
  -H "Cookie: session=your_session" \
  -d '{"path": "TestInstitution"}'
```

### Test Get Hierarchy

```bash
curl -X POST http://localhost:8000/authority \
  -H "Cookie: session=your_session"
```

---

## Related Documentation

- [Main README](../../README.md)
- [API Documentation](../../docs/API.md)
- [Database Documentation](../../docs/DATABASE.md)
- [Architecture Documentation](../../docs/ARCHITECTURE.md)

