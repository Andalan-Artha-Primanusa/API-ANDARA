IF OBJECT_ID('andalan_asset_audits', 'U') IS NULL
BEGIN
    CREATE TABLE andalan_asset_audits (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
        asset_id BIGINT NOT NULL,
        audited_by NVARCHAR(255) NOT NULL,
        audited_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        location NVARCHAR(255) NULL,
        status NVARCHAR(50) NOT NULL DEFAULT 'audited',
        notes NVARCHAR(MAX) NULL,
        created_at DATETIME2 NULL,
        updated_at DATETIME2 NULL,
        CONSTRAINT FK_andalan_asset_audits_asset FOREIGN KEY (asset_id) REFERENCES andalan_assets(id) ON DELETE CASCADE
    );
END;
