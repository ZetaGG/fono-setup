#!/usr/bin/env bash
# fono-mcp-wrapper: bridges OpenCode to Fono MCP server via stdio.
# OpenCode config: "command": ["fono-mcp-wrapper"]
# Requires: fono binary in PATH with MCP enabled (fono use mcp-server on)

exec fono mcp serve
