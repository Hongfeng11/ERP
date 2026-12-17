-- Repair the original demo admin hash only. Existing customized passwords are preserved.
UPDATE sys_users
SET password_hash = '$2a$10$4oQwh3WHES8qN4ZZ2poKwui5fEfmbi0PolY2ME7guzsaMBiOByehy'
WHERE username = 'admin'
  AND password_hash = '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy';
