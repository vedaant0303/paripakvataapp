-- Create table for storing book content pages
CREATE TABLE IF NOT EXISTS book_contents (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  book_id TEXT NOT NULL,
  page_number INTEGER NOT NULL,
  content TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  
  UNIQUE(book_id, page_number)
);

-- Create index for faster lookups
CREATE INDEX IF NOT EXISTS idx_book_contents_book_id ON book_contents(book_id);

-- Enable Row Level Security
ALTER TABLE book_contents ENABLE ROW LEVEL SECURITY;

-- Create policy to allow authenticated users to read all book contents
CREATE POLICY "Allow authenticated users to read book contents"
ON book_contents FOR SELECT
TO authenticated
USING (true);

-- Create policy to allow authenticated users to insert/update book contents
CREATE POLICY "Allow authenticated users to insert book contents"
ON book_contents FOR INSERT
TO authenticated
WITH CHECK (true);

CREATE POLICY "Allow authenticated users to update book contents"
ON book_contents FOR UPDATE
TO authenticated
USING (true);

-- Create policy to allow authenticated users to delete book contents
CREATE POLICY "Allow authenticated users to delete book contents"
ON book_contents FOR DELETE
TO authenticated
USING (true);

-- Create trigger to automatically update updated_at timestamp
CREATE OR REPLACE FUNCTION update_book_contents_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = timezone('utc'::text, now());
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_book_contents_updated_at
  BEFORE UPDATE ON book_contents
  FOR EACH ROW
  EXECUTE FUNCTION update_book_contents_updated_at();

COMMENT ON TABLE book_contents IS 'Stores paginated content for books in the health library';
