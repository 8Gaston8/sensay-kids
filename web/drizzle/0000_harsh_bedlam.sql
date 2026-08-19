CREATE TABLE `feedback` (
	`id` text PRIMARY KEY NOT NULL,
	`topic` text NOT NULL,
	`message` text NOT NULL,
	`source` text NOT NULL,
	`created_at` text NOT NULL
);
