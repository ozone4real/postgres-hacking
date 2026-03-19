CREATE TABLE users (
  id bigserial PRIMARY KEY,
  organization_id bigserial,
  last_accessed_at timestamptz,
  name text NOT NULL
);

CREATE TABLE role_assignments (
  id bigserial PRIMARY KEY,
  organization_id bigserial,
  user_id bigserial REFERENCES users(id),
  role text NOT NULL
);

CREATE INDEX CONCURRENTLY idx_role_assignments_user_id ON role_assignments (user_id);

INSERT INTO
  role_assignments (user_id, organization_id, role)
SELECT
  id,
  organization_id,
  CASE
    WHEN random() < 0.5 THEN 'admin'
    ELSE 'user'
  END AS role
FROM
  users
WHERE
  round(random()) :: int :: boolean;

CREATE INDEX CONCURRENTLY idx_organization_id_id ON users (organization_id, id);

CREATE INDEX CONCURRENTLY idx_users_last_accessed_at ON users (last_accessed_at);

CREATE INDEX CONCURRENTLY search_idx_users_name ON users USING gin (name gin_trgm_ops);

-- Generate 1 million random users, let the name be random and not predictable.
INSERT INTO
  users (name, organization_id)
SELECT
  md5(random() :: text) AS name,
  (random() * 10000) :: bigint AS organization_id
FROM
  generate_series(1, 1000000) AS s;

--- Update 50k random users name
UPDATE
  users
SET
  name = md5(random() :: text)
WHERE
  id IN (
    SELECT
      id
    FROM
      users
    ORDER BY
      random()
    LIMIT
      50000
  );

--- Delete 50k random users name
DELETE FROM
  users
WHERE
  id IN (
    SELECT
      id
    FROM
      users
    ORDER BY
      random()
    LIMIT
      300000
  );

CREATE INDEX CONCURRENTLY idx_organizations_name_id ON organizations (name, id);

MERGE INTO users USING (
  VALUES
    ('ezenwaogbonna1@gmail.com')
) AS old(name) ON old.name = users.name
WHEN MATCHED THEN DO NOTHING
WHEN NOT MATCHED THEN
INSERT
  (name)
VALUES
  ('ezenwaogbonna1@gmail.com');

CREATE TABLE bookings (
  id bigserial PRIMARY KEY,
  start_time timestamptz,
  end_time timestamptz,
  CONSTRAINT no_overlap EXCLUDE USING gist (
    id :: text WITH =,
    tstzrange(start_time, end_time) WITH & &
  )
);

CREATE INDEX CONCURRENTLY idx_organization_id_name ON users (organization_id, name);