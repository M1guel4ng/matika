from fastapi import APIRouter

from app.api.v1.routes import admin, auth, catalog, math_tools, progress, sessions

api_router = APIRouter(prefix="/api/v1")
api_router.include_router(auth.router)
api_router.include_router(catalog.router)
api_router.include_router(sessions.router)
api_router.include_router(progress.router)
api_router.include_router(math_tools.router)
api_router.include_router(admin.router)
