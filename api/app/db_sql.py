from sqlalchemy import create_engine
from app.config import MYSQL_URL

engine = create_engine(MYSQL_URL, pool_pre_ping=True)