# Database Documentation

Complete database schema and query documentation for the Skiller Admin Dashboard.

---

## Table of Contents

1. [Database Overview](#database-overview)
2. [Database Extensions](#database-extensions)
3. [Schema Design](#schema-design)
4. [Tables](#tables)
5. [Relationships](#relationships)
6. [Indexes](#indexes)
7. [Query Patterns](#query-patterns)
8. [Hierarchical Data (ltree)](#hierarchical-data-ltree)

---

## Database Overview

### Database System
- **PostgreSQL** 12 or higher
- **Database Name**: `skiller`
- **Connection**: Via `psycopg2` adapter

### Key Features
- **Hierarchical Data**: Using PostgreSQL `ltree` extension
- **UUID Support**: Using `uuid-ossp` extension
- **Array Support**: PostgreSQL arrays for multi-value fields
- **Referential Integrity**: Foreign key constraints

---

## Database Extensions

### 1. ltree Extension

Used for hierarchical data representation (institution structure).

```sql
CREATE EXTENSION IF NOT EXISTS "ltree";
```

**Purpose**: Store and query hierarchical paths like:
- `AIKTC`
- `AIKTC.Engineering`
- `AIKTC.Engineering.Computer`
- `AIKTC.Engineering.Computer.FE`

### 2. uuid-ossp Extension

Used for generating UUIDs.

```sql
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
```

**Usage**: Generate UUIDs for primary keys:
```sql
uuid_generate_v4()
```

---

## Schema Design

### Design Principles

1. **Normalization**: Third normal form where applicable
2. **Referential Integrity**: Foreign keys enforce relationships
3. **Hierarchical Structure**: ltree for organizational hierarchy
4. **Audit Fields**: `created_at`, `updated_at` timestamps
5. **Soft Deletes**: Consider implementing for production

---

## Tables

### 1. hierarchy

Stores hierarchical organizational structure using ltree.

**Columns**:
- `id` (SERIAL PRIMARY KEY): Unique identifier
- `path` (LTREE NOT NULL): Hierarchical path (e.g., "AIKTC.Engineering.Computer")

**Indexes**:
- `path_gist_idx`: GiST index on `path` column for efficient queries

**Example Data**:
```
id | path
---|--------------------------
1  | AIKTC
2  | AIKTC.Engineering
3  | AIKTC.Engineering.Computer
4  | AIKTC.Engineering.Computer.FE
```

**Query Examples**:
```sql
-- Find all children of AIKTC.Engineering
SELECT * FROM hierarchy WHERE path <@ 'AIKTC.Engineering';

-- Find parent of a node
SELECT * FROM hierarchy WHERE path @> 'AIKTC.Engineering.Computer';
```

---

### 2. role

User role definitions.

**Columns**:
- `id` (INT PRIMARY KEY): Role identifier
- `name` (VARCHAR(20) NOT NULL): Role name

**Data**:
```
id | name
---|----------
1  | Admin
2  | Professor
3  | Alumni
4  | Student
```

---

### 3. people

User accounts and profiles.

**Columns**:
- `id` (UUID PRIMARY KEY): Unique user identifier
- `first_name` (VARCHAR(50) NOT NULL): First name
- `last_name` (VARCHAR(50) NOT NULL): Last name
- `phone` (CHAR(10) NOT NULL UNIQUE): Phone number
- `password` (CHAR(60) NOT NULL): Bcrypt hashed password
- `role` (INT NOT NULL): Foreign key to `role.id`
- `belongs_to` (INTEGER ARRAY): Array of hierarchy IDs
- `created_at` (TIMESTAMP NOT NULL DEFAULT NOW()): Account creation time
- `updated_at` (TIMESTAMP): Last update time

**Indexes**:
- Unique index on `phone`

**Relationships**:
- `role` → `role.id`

**Example Query**:
```sql
-- Find all students in Computer Engineering
SELECT * FROM people 
WHERE role = 4 
AND 3 = ANY(belongs_to);  -- Assuming 3 is Computer Engineering ID
```

---

### 4. session

Active user sessions.

**Columns**:
- `user_id` (UUID PRIMARY KEY): Foreign key to `people.id`
- `token` (CHAR(60) NOT NULL): Session token
- `expiry_date` (DATE NOT NULL DEFAULT CURRENT_DATE+90): Session expiry

**Relationships**:
- `user_id` → `people.id`

**Note**: Uses UPSERT to avoid primary key violations:
```sql
INSERT INTO session (user_id, token) 
VALUES ('uuid', 'token')
ON CONFLICT (user_id) 
DO UPDATE SET token = EXCLUDED.token;
```

---

### 5. post

User posts/content.

**Columns**:
- `id` (BIGSERIAL PRIMARY KEY): Post identifier
- `user_id` (UUID NOT NULL): Foreign key to `people.id`
- `image_url` (VARCHAR(100)): Optional image URL
- `title` (VARCHAR(100) NOT NULL): Post title
- `description` (VARCHAR(1000) NOT NULL): Post content
- `for_whom` (INTEGER ARRAY NOT NULL): Array of hierarchy IDs (target audience)
- `created_at` (TIMESTAMP NOT NULL DEFAULT NOW()): Post creation time
- `updated_at` (TIMESTAMP): Last update time

**Relationships**:
- `user_id` → `people.id`

**Query Examples**:
```sql
-- Find posts for specific hierarchy
SELECT * FROM post WHERE 6 = ANY(for_whom);

-- Find posts for multiple hierarchies
SELECT * FROM post 
WHERE 6 = ANY(for_whom) OR 3 = ANY(for_whom);
```

---

### 6. comment

Comments on posts (self-referential for replies).

**Columns**:
- `id` (BIGSERIAL PRIMARY KEY): Comment identifier
- `response_to` (BIGINT): Foreign key to `comment.id` (for replies)
- `post_id` (BIGINT NOT NULL): Foreign key to `post.id`
- `user_id` (UUID NOT NULL): Foreign key to `people.id`
- `message` (VARCHAR(250)): Comment text
- `created_at` (TIMESTAMP NOT NULL DEFAULT NOW()): Comment creation time
- `updated_at` (TIMESTAMP): Last update time

**Relationships**:
- `response_to` → `comment.id` (self-referential)
- `post_id` → `post.id`
- `user_id` → `people.id`

**Structure**: Supports nested comments (replies to comments)

---

### 7. like

Post likes/reactions.

**Columns**:
- `post_id` (BIGINT): Foreign key to `post.id`
- `user_id` (UUID NOT NULL): Foreign key to `people.id`
- `created_at` (TIMESTAMP NOT NULL DEFAULT NOW()): Like timestamp

**Relationships**:
- `post_id` → `post.id`
- `user_id` → `people.id`

**Note**: Composite primary key on (`post_id`, `user_id`) recommended

---

### 8. report

Reports for inappropriate content.

**Columns**:
- `post_id` (BIGINT): Foreign key to `post.id`
- `user_id` (UUID NOT NULL): Foreign key to `people.id`
- `reason` (VARCHAR(250) NOT NULL): Report reason
- `created_at` (TIMESTAMP NOT NULL DEFAULT NOW()): Report timestamp

**Relationships**:
- `post_id` → `post.id`
- `user_id` → `people.id`

---

### 9. user_live (Inferred)

Tracks active/live users.

**Columns** (inferred from code):
- `id` (PRIMARY KEY): Session identifier
- `user_id` (UUID): Foreign key to `people.id`
- `created_at` (TIMESTAMP): Entry timestamp
- `updated_at` (TIMESTAMP): Last activity timestamp

**Purpose**: Used for real-time user tracking and usage statistics

**Cleanup**: Old records (>10 minutes) are deleted by Celery task

---

### 10. usage (Inferred)

Usage statistics aggregated by Celery.

**Columns** (inferred from code):
- `id` (PRIMARY KEY): Record identifier
- `student_live` (INT): Number of active students
- `student_usage` (DECIMAL): Student usage hours
- `alumni_live` (INT): Number of active alumni
- `alumni_usage` (DECIMAL): Alumni usage hours
- `staff_live` (INT): Number of active staff
- `staff_usage` (DECIMAL): Staff usage hours
- `recorded_at` (TIMESTAMP): Statistics timestamp

**Purpose**: Historical usage statistics updated every 20 seconds by Celery Beat

---

### 11. otp (Inferred)

OTP storage for password reset.

**Columns** (inferred from code):
- `email` (VARCHAR): User email
- `otp` (VARCHAR): OTP code
- `expire_at` (TIMESTAMP): Expiration timestamp

**Purpose**: Temporary OTP storage with expiration

---

## Relationships

### Entity Relationship Diagram

```
role (1) ──< (many) people
                │
                ├──< (many) post
                │       │
                │       ├──< (many) comment
                │       ├──< (many) like
                │       └──< (many) report
                │
                ├──< (1) session
                └──< (many) user_live

hierarchy (many) ──< (many) people.belongs_to (array)
hierarchy (many) ──< (many) post.for_whom (array)
```

### Key Relationships

1. **people → role**: Many-to-one (many users, one role)
2. **people → post**: One-to-many (one user, many posts)
3. **post → comment**: One-to-many (one post, many comments)
4. **comment → comment**: Self-referential (replies)
5. **post → like**: Many-to-many (many users can like many posts)
6. **people → hierarchy**: Many-to-many via arrays

---

## Indexes

### Existing Indexes

1. **hierarchy.path_gist_idx**: GiST index on `path` column
   ```sql
   CREATE INDEX path_gist_idx ON hierarchy USING GIST (path);
   ```
   **Purpose**: Efficient hierarchical queries

### Recommended Additional Indexes

```sql
-- People table
CREATE INDEX idx_people_role ON people(role);
CREATE INDEX idx_people_phone ON people(phone);  -- Already unique

-- Post table
CREATE INDEX idx_post_user_id ON post(user_id);
CREATE INDEX idx_post_created_at ON post(created_at);
CREATE INDEX idx_post_for_whom ON post USING GIN(for_whom);  -- For array queries

-- Comment table
CREATE INDEX idx_comment_post_id ON comment(post_id);
CREATE INDEX idx_comment_user_id ON comment(user_id);

-- Like table
CREATE INDEX idx_like_post_id ON "like"(post_id);
CREATE INDEX idx_like_user_id ON "like"(user_id);

-- Session table
CREATE INDEX idx_session_expiry ON session(expiry_date);

-- User live table
CREATE INDEX idx_user_live_created_at ON user_live(created_at);
CREATE INDEX idx_user_live_updated_at ON user_live(updated_at);
```

---

## Query Patterns

### 1. Hierarchical Queries

**Find all children**:
```sql
SELECT * FROM hierarchy 
WHERE path <@ 'AIKTC.Engineering';
```

**Find all ancestors**:
```sql
SELECT * FROM hierarchy 
WHERE path @> 'AIKTC.Engineering.Computer';
```

**Find direct children**:
```sql
SELECT * FROM hierarchy 
WHERE path ~ 'AIKTC.Engineering.*{1}';
```

### 2. Array Queries

**Check if value exists in array**:
```sql
SELECT * FROM post WHERE 6 = ANY(for_whom);
```

**Check multiple values**:
```sql
SELECT * FROM post 
WHERE 6 = ANY(for_whom) OR 3 = ANY(for_whom);
```

**Count array elements**:
```sql
SELECT id, array_length(belongs_to, 1) as branch_count 
FROM people;
```

### 3. Engagement Queries

**Posts by date**:
```sql
SELECT date(created_at) as day, count(*) 
FROM post 
WHERE created_at > current_date - interval '7 days' 
GROUP BY day 
ORDER BY day;
```

**Comments by date**:
```sql
SELECT date(created_at) as day, count(*) 
FROM comment 
WHERE created_at > current_date - interval '7 days' 
GROUP BY day 
ORDER BY day;
```

**Likes by date**:
```sql
SELECT date(created_at) as day, count(*) 
FROM "like" 
WHERE created_at > current_date - interval '7 days' 
GROUP BY day 
ORDER BY day;
```

### 4. User Statistics

**User count by role**:
```sql
SELECT role, count(*) 
FROM people 
GROUP BY role 
ORDER BY role;
```

**Live user count** (30-second intervals):
```sql
SELECT count(*), 1 as interval 
FROM user_live 
WHERE (created_at BETWEEN (now()::timestamp - 0 * interval '30 second') 
    AND (now()::timestamp - 1 * interval '30 second'))
OR (updated_at BETWEEN (now()::timestamp - 0 * interval '30 second') 
    AND (now()::timestamp - 1 * interval '30 second'))
OR (created_at < (now()::timestamp - 0 * interval '30 second') 
    AND (updated_at IS NULL 
    OR updated_at > (now()::timestamp - 1 * interval '30 second')));
```

### 5. Usage Statistics Query

**Calculate usage statistics** (used by Celery):
```sql
WITH ins1 AS (
    SELECT 
        user_live.user_id as user_id,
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
GROUP BY role;
```

---

## Hierarchical Data (ltree)

### ltree Path Format

Paths use dot notation:
- `AIKTC`
- `AIKTC.Engineering`
- `AIKTC.Engineering.Computer`
- `AIKTC.Engineering.Computer.FE`

### ltree Operators

- `<@`: Is descendant of
- `@>`: Is ancestor of
- `~`: Matches lquery pattern
- `?`: Matches ltxtquery

### Common Patterns

**Find all descendants**:
```sql
SELECT * FROM hierarchy WHERE path <@ 'AIKTC.Engineering';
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

## Database Maintenance

### Backup

```bash
pg_dump -U postgres -d skiller > backup.sql
```

### Restore

```bash
psql -U postgres -d skiller < backup.sql
```

### Vacuum

```sql
VACUUM ANALYZE;
```

### Connection Pooling

Consider using connection pooling (e.g., PgBouncer) for production.

---

## Security Considerations

1. **Password Hashing**: Use bcrypt (already implemented)
2. **SQL Injection**: Use parameterized queries (already implemented)
3. **Connection Security**: Use SSL in production
4. **Access Control**: Limit database user permissions
5. **Backup Encryption**: Encrypt database backups

---

## Performance Optimization

1. **Indexes**: Add indexes on frequently queried columns
2. **Query Optimization**: Use EXPLAIN ANALYZE for slow queries
3. **Connection Pooling**: Reduce connection overhead
4. **Partitioning**: Consider table partitioning for large tables
5. **Materialized Views**: For complex aggregations

---

## Summary

The database schema supports:

- ✅ Hierarchical organizational structure (ltree)
- ✅ User management with roles
- ✅ Content management (posts, comments, likes)
- ✅ Real-time user tracking
- ✅ Usage statistics
- ✅ Flexible relationships via arrays

---

**Related Documentation**:
- [Setup Guide](SETUP.md) - Database setup instructions
- [Architecture Documentation](ARCHITECTURE.md) - System architecture
- [API Documentation](API.md) - API endpoints

