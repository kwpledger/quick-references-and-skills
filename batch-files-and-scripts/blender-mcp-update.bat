@echo off
set "BLENDERMCP_ADDONS_DIR=%LOCALAPPDATA%\Packages\BlenderFoundation.Blender_ppwjx1n5r4v9t\LocalCache\Roaming\Blender Foundation\Blender\5.3\scripts\addons"
start "MCP for Blender Update" powershell -NoExit -Command "uvx mcp-for-blender@latest update"