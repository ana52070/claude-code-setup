# Project Name

> One-line description of what this project does.

## Tech Stack

- Framework: FastAPI / Django
- Language: Python 3.x
- Database: PostgreSQL
- Key Libraries:

## Getting Started

```bash
# Create virtual environment
python -m venv .venv
source .venv/bin/activate  # Windows: .venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt
pip install -r requirements-dev.txt

# Run migrations
python manage.py migrate

# Start server
uvicorn app.main:app --reload

# Run tests
pytest
```

## Project Structure

```
src/
├── app/
│   ├── api/         # API routes
│   ├── models/      # Database models
│   ├── schemas/     # Pydantic schemas
│   ├── services/    # Business logic
│   └── core/        # Config, middleware
├── tests/
├── alembic/         # DB migrations
└── scripts/         # Utility scripts
```

## Conventions

- Type hints on all functions
- Use async for I/O operations
- Follow PEP 8 (enforced by ruff)
- Docstrings for public APIs
- Pydantic v2 for data validation

## Commands

```bash
# Format code
ruff check --fix

# Type check
mypy src/

# Run lint
ruff check src/
```
