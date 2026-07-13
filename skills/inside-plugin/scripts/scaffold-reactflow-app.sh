#!/usr/bin/env bash
# Scaffolds a Vite + React + React Flow project for visualizing a plugin's flow.
#
# Usage:
#   ./scaffold-reactflow-app.sh <project-name> [path-to-plugin-flow-data.json]
#
# Creates <project-name>/ with a Vite React app, installs the React Flow
# library (@xyflow/react, falling back to reactflow if unavailable) and dagre
# for auto-layout, and drops the flow data JSON into src/data/.

set -euo pipefail

PROJECT_NAME="${1:?Usage: scaffold-reactflow-app.sh <project-name> [path-to-plugin-flow-data.json]}"
DATA_FILE="${2:-}"

echo "==> Scaffolding Vite React app: $PROJECT_NAME"
npm create vite@latest "$PROJECT_NAME" -- --template react

cd "$PROJECT_NAME"

echo "==> Installing dependencies"
npm install

# Prefer the current package name; fall back to the legacy one if unavailable.
if npm view @xyflow/react version >/dev/null 2>&1; then
  echo "==> Installing @xyflow/react"
  npm install @xyflow/react dagre
  FLOW_IMPORT="@xyflow/react"
else
  echo "==> @xyflow/react not found, falling back to reactflow"
  npm install reactflow dagre
  FLOW_IMPORT="reactflow"
fi

mkdir -p src/data src/nodes src/layout src/components src/styles

if [ -n "$DATA_FILE" ] && [ -f "$DATA_FILE" ]; then
  echo "==> Copying plugin flow data"
  cp "$DATA_FILE" src/data/plugin-flow-data.json
else
  echo "==> No data file provided — writing an empty placeholder"
  echo '{"plugin": {"name": "unknown", "version": "0.0.0", "mainFile": ""}, "nodes": [], "edges": []}' \
    > src/data/plugin-flow-data.json
fi

echo "==> Done. React Flow import path to use: $FLOW_IMPORT"
echo "==> Next: follow references/reactflow-guide.md to build nodes/App.jsx, then:"
echo "      cd $PROJECT_NAME && npm run dev"
