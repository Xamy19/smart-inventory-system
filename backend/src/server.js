import app from './app.js';
import { pool, testDatabaseConnection } from './config/db.js';
import { env } from './config/env.js';

async function startServer() {
  try {
    const info = await testDatabaseConnection();
    console.log(`Connected to database "${info.db_name}" (server ${info.version})`);

    const server = app.listen(env.port, () => {
      console.log(`Smart Inventory API listening on http://localhost:${env.port}`);
    });

    const shutdown = async (signal) => {
      console.log(`\n${signal} received. Shutting down gracefully...`);
      server.close(async () => {
        await pool.end();
        process.exit(0);
      });
    };

    process.on('SIGINT', () => shutdown('SIGINT'));
    process.on('SIGTERM', () => shutdown('SIGTERM'));
  } catch (err) {
    console.error('Failed to start server:', err.message);
    process.exit(1);
  }
}

startServer();
