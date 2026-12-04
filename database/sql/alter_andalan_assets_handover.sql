IF COL_LENGTH('andalan_assets', 'asset_type') IS NULL ALTER TABLE andalan_assets ADD asset_type NVARCHAR(100) NULL;
IF COL_LENGTH('andalan_assets', 'nik') IS NULL ALTER TABLE andalan_assets ADD nik NVARCHAR(100) NULL;
IF COL_LENGTH('andalan_assets', 'position_name') IS NULL ALTER TABLE andalan_assets ADD position_name NVARCHAR(255) NULL;
IF COL_LENGTH('andalan_assets', 'department_name') IS NULL ALTER TABLE andalan_assets ADD department_name NVARCHAR(255) NULL;
IF COL_LENGTH('andalan_assets', 'branch_name') IS NULL ALTER TABLE andalan_assets ADD branch_name NVARCHAR(255) NULL;
IF COL_LENGTH('andalan_assets', 'handed_over_by') IS NULL ALTER TABLE andalan_assets ADD handed_over_by NVARCHAR(255) NULL;
IF COL_LENGTH('andalan_assets', 'received_by') IS NULL ALTER TABLE andalan_assets ADD received_by NVARCHAR(255) NULL;
IF COL_LENGTH('andalan_assets', 'project_id') IS NULL ALTER TABLE andalan_assets ADD project_id NVARCHAR(100) NULL;
IF COL_LENGTH('andalan_assets', 'active_date') IS NULL ALTER TABLE andalan_assets ADD active_date DATE NULL;
IF COL_LENGTH('andalan_assets', 'lifetime') IS NULL ALTER TABLE andalan_assets ADD lifetime DECIMAL(5,2) NULL;
IF COL_LENGTH('assets', 'project_id') IS NULL ALTER TABLE assets ADD project_id NVARCHAR(100) NULL;
IF COL_LENGTH('assets', 'active_date') IS NULL ALTER TABLE assets ADD active_date DATE NULL;
IF COL_LENGTH('assets', 'lifetime') IS NULL ALTER TABLE assets ADD lifetime DECIMAL(5,2) NULL;

UPDATE andalan_assets
SET active_date = COALESCE(active_date, CAST(created_at AS DATE), CAST(GETDATE() AS DATE)),
    lifetime = COALESCE(lifetime, CASE
        WHEN LOWER(CONCAT(category, ' ', name)) LIKE '%starlink%' THEN 4.00
        WHEN LOWER(CONCAT(category, ' ', name)) LIKE '%laptop%' THEN 3.50
        WHEN LOWER(CONCAT(category, ' ', name)) LIKE '%batre%'
          OR LOWER(CONCAT(category, ' ', name)) LIKE '%battery%' THEN 1.50
        WHEN LOWER(CONCAT(category, ' ', name)) LIKE '%handy talky%'
          OR LOWER(CONCAT(category, ' ', name)) LIKE '%handheld%'
          OR LOWER(CONCAT(category, ' ', name)) LIKE '%ht%' THEN 3.00
        WHEN LOWER(CONCAT(category, ' ', name)) LIKE '%rig%' THEN 3.00
        ELSE NULL
    END)
WHERE active_date IS NULL OR lifetime IS NULL;

UPDATE assets
SET active_date = COALESCE(active_date, purchase_date, CAST(created_at AS DATE), CAST(GETDATE() AS DATE)),
    lifetime = COALESCE(lifetime, CASE
        WHEN LOWER(CONCAT(category, ' ', name)) LIKE '%starlink%' THEN 4.00
        WHEN LOWER(CONCAT(category, ' ', name)) LIKE '%laptop%' THEN 3.50
        WHEN LOWER(CONCAT(category, ' ', name)) LIKE '%batre%'
          OR LOWER(CONCAT(category, ' ', name)) LIKE '%battery%' THEN 1.50
        WHEN LOWER(CONCAT(category, ' ', name)) LIKE '%handy talky%'
          OR LOWER(CONCAT(category, ' ', name)) LIKE '%handheld%'
          OR LOWER(CONCAT(category, ' ', name)) LIKE '%ht%' THEN 3.00
        WHEN LOWER(CONCAT(category, ' ', name)) LIKE '%rig%' THEN 3.00
        ELSE NULL
    END)
WHERE active_date IS NULL OR lifetime IS NULL;

IF OBJECT_ID('menus', 'U') IS NOT NULL
BEGIN
    IF NOT EXISTS (SELECT 1 FROM menus WHERE [key] = 'assets.dashboard')
    BEGIN
        INSERT INTO menus ([key], label, path, icon, parent_key, sort_order, is_active, created_at, updated_at)
        VALUES ('assets.dashboard', 'Dashboard Aset', '/assets/dashboard', 'LayoutDashboard', 'assets', 61, 1, SYSDATETIME(), SYSDATETIME());
    END;

    IF OBJECT_ID('menu_required_permissions', 'U') IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM menu_required_permissions WHERE menu_key = 'assets.dashboard' AND permission_name = 'asset.view')
    BEGIN
        INSERT INTO menu_required_permissions (menu_key, permission_name, created_at, updated_at)
        VALUES ('assets.dashboard', 'asset.view', SYSDATETIME(), SYSDATETIME());
    END;

    IF OBJECT_ID('menu_permissions', 'U') IS NOT NULL AND OBJECT_ID('roles', 'U') IS NOT NULL
    BEGIN
        INSERT INTO menu_permissions (menu_key, role_id, created_at, updated_at)
        SELECT 'assets.dashboard', roles.id, SYSDATETIME(), SYSDATETIME()
        FROM roles
        WHERE NOT EXISTS (SELECT 1 FROM menu_permissions WHERE menu_key = 'assets.dashboard' AND role_id = roles.id);
    END;
END;

IF OBJECT_ID('permissions', 'U') IS NOT NULL AND OBJECT_ID('roles', 'U') IS NOT NULL AND OBJECT_ID('role_permissions', 'U') IS NOT NULL
BEGIN
    IF NOT EXISTS (SELECT 1 FROM permissions WHERE name = 'asset.create')
    BEGIN
        INSERT INTO permissions (name, created_at, updated_at)
        VALUES ('asset.create', SYSDATETIME(), SYSDATETIME());
    END;

    INSERT INTO role_permissions (role_id, permission_id)
    SELECT roles.id, permissions.id
    FROM roles
    CROSS JOIN permissions
    WHERE permissions.name = 'asset.create'
      AND NOT EXISTS (
          SELECT 1 FROM role_permissions existing
          WHERE existing.role_id = roles.id AND existing.permission_id = permissions.id
      );
END;

IF OBJECT_ID('andalan_asset_transfer_history', 'U') IS NULL
BEGIN
    CREATE TABLE andalan_asset_transfer_history (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
        asset_id BIGINT NOT NULL,
        from_employee_name NVARCHAR(255) NULL,
        to_employee_id NVARCHAR(100) NULL,
        to_employee_name NVARCHAR(255) NULL,
        handed_over_by NVARCHAR(255) NULL,
        notes NVARCHAR(MAX) NULL,
        transferred_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        created_at DATETIME2 NULL,
        updated_at DATETIME2 NULL,
        CONSTRAINT FK_asset_transfer_history_asset FOREIGN KEY (asset_id) REFERENCES andalan_assets(id) ON DELETE CASCADE
    );
END;
