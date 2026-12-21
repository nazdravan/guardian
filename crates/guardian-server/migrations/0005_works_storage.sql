-- Where "Collect works" uploads: an rclone remote ("key = value" lines, with its
-- secret; never returned by the API) and the folder on it.
ALTER TABLE settings ADD COLUMN works_config TEXT NOT NULL DEFAULT '';
ALTER TABLE settings ADD COLUMN works_path TEXT NOT NULL DEFAULT 'Guardian';
