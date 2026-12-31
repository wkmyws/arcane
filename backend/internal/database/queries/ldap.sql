-- name: ListLdapUsers :many
SELECT * FROM users WHERE ldap_id IS NOT NULL ORDER BY ldap_id;

-- name: LockLdapUsers :exec
SELECT id FROM users WHERE ldap_id IS NOT NULL ORDER BY id FOR UPDATE;

-- name: LockAllUserClaims :exec
SELECT pg_advisory_xact_lock(hashtext('users.claims'), 0);

-- name: UpdateLdapUser :exec
UPDATE users SET username = @username, display_name = @display_name, email = @email, disabled = FALSE, updated_at = @updated_at WHERE id = @id;

-- name: DisableUser :exec
UPDATE users SET disabled = TRUE, updated_at = @updated_at WHERE id = @id;

-- name: ListGlobalGroupRoles :many
SELECT group_id, role_id FROM group_role_assignments WHERE environment_id IS NULL;

-- name: ListSyncedAccess :many
SELECT user_id, role_id, COALESCE(environment_id, '') AS environment_id, COALESCE(resource_id, '') AS resource_id, CAST('' AS TEXT) AS group_id
FROM user_role_assignments WHERE user_role_assignments.source = @source
UNION ALL
SELECT user_id, '', '', '', group_id FROM group_members WHERE group_members.source = @source;
