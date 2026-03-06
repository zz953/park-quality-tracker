# Codebook / Schema: facility_issues

## Table: facility_issues
Stores facility issue reports submitted by users.

### Columns
- id (int8, primary key, identity): auto-generated ID
- created_at (timestamptz, default now()): report timestamp
- park_name (text, NOT NULL): park name
- issue_type (text, NOT NULL): issue category (Restroom/Trash/Lighting/Trail/Signage)
- severity (int4, NOT NULL): severity score 1–5
- status (text, default 'Open'): issue status
- notes (text, nullable): optional description