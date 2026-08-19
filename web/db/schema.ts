import { sqliteTable, text } from "drizzle-orm/sqlite-core";

export const feedback = sqliteTable("feedback", {
  id: text("id").primaryKey(),
  topic: text("topic").notNull(),
  message: text("message").notNull(),
  source: text("source").notNull(),
  createdAt: text("created_at").notNull(),
});
