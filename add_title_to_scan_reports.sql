-- Add 'title' column to scan_reports table
-- This allows Gemini AI to provide a proper title for each medical report

-- Add the title column if it doesn't exist
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_name = 'scan_reports' 
        AND column_name = 'title'
    ) THEN
        ALTER TABLE scan_reports 
        ADD COLUMN title TEXT DEFAULT 'Medical Report';
        
        RAISE NOTICE '✅ Added title column to scan_reports table';
    ELSE
        RAISE NOTICE 'ℹ️ title column already exists in scan_reports table';
    END IF;
END $$;

-- Update existing reports with a default title (optional)
UPDATE scan_reports 
SET title = 'Medical Report'
WHERE title IS NULL;

-- Verify the column was added
SELECT column_name, data_type, is_nullable, column_default
FROM information_schema.columns
WHERE table_name = 'scan_reports'
AND column_name = 'title';

-- Show all columns in scan_reports table
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'scan_reports'
ORDER BY ordinal_position;
