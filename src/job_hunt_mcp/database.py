import sqlite3
from pathlib import Path
from typing import Optional

class Database:
    def __init__(self, db_path: Optional[str] = None):
        """Initialize database connection.

        Args:
            db_path: Path to SQLite database file. If None, uses default location.
        """
        if db_path is None:
            # Default to user's home directory
            db_dir = Path.home() / ".job_hunt_mcp"
            db_dir.mkdir(exist_ok=True)
            db_path = str(db_dir / "jobs.db")

        self.db_path = db_path
        self.conn: Optional[sqlite3.Connection] = None

    def connect(self):
        """Establish database connection."""
        self.conn = sqlite3.connect(self.db_path)
        self.conn.row_factory = sqlite3.Row  # Return rows as dictionaries
        return self.conn

    def close(self):
        """Close database connection."""
        if self.conn:
            self.conn.close()
            self.conn = None

    def initialize_schema(self):
        """Create database tables from schema.sql file."""
        schema_path = Path(__file__).parent / "schema.sql"

        with open(schema_path, 'r') as f:
            schema_sql = f.read()

        cursor = self.conn.cursor()
        cursor.executescript(schema_sql)
        self.conn.commit()
        print(f"Database initialized at {self.db_path}")

    def __enter__(self):
        """Context manager entry."""
        self.connect()
        return self

    def __exit__(self, exc_type, exc_val, exc_tb):
        """Context manager exit."""
        self.close()


def init_database(db_path: Optional[str] = None):
    """Initialize the database with schema.

    Args:
        db_path: Optional custom path for database file.
    """
    db = Database(db_path)
    db.connect()
    db.initialize_schema()
    db.close()
    print("✅ Database setup complete!")


if __name__ == "__main__":
    # Run this file directly to initialize the database
    init_database()
