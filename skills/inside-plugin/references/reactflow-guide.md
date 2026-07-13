# React Flow Project Guide

Conventions for turning `plugin-flow-data.json` (see `wp-exploration-guide.md`) into an interactive diagram.

## Package name

The library at https://reactflow.dev/ is published on npm as **`reactflow`**, and the newer major version has moved to the scoped package **`@xyflow/react`**. Check npm before installing (`npm view reactflow version` / `npm view @xyflow/react version`) and use whichever is current — prefer `@xyflow/react` if it's the actively maintained one, since `reactflow` is the legacy name kept for compatibility. Update all imports accordingly (`import { ReactFlow, Background, Controls, MiniMap } from '@xyflow/react'` and `import '@xyflow/react/dist/style.css'`).

## Project structure

```
plugin-flow-viewer/
├── src/
│   ├── main.jsx
│   ├── App.jsx                  # loads plugin-flow-data.json, renders <ReactFlow>
│   ├── data/
│   │   └── plugin-flow-data.json
│   ├── nodes/
│   │   ├── index.js              # nodeTypes map passed to <ReactFlow nodeTypes={...} />
│   │   ├── RestEntryNode.jsx
│   │   ├── AjaxEntryNode.jsx
│   │   ├── ShortcodeEntryNode.jsx
│   │   ├── AdminPageEntryNode.jsx
│   │   ├── CronEntryNode.jsx
│   │   ├── BlockEntryNode.jsx
│   │   ├── ActionNode.jsx
│   │   ├── FilterNode.jsx
│   │   ├── FunctionNode.jsx
│   │   ├── ClassNode.jsx
│   │   ├── DbTableNode.jsx
│   │   ├── OptionNode.jsx
│   │   ├── TransientNode.jsx
│   │   └── AssetNode.jsx
│   ├── layout/
│   │   └── autoLayout.js         # dagre/elkjs layout helper
│   ├── components/
│   │   ├── DetailPanel.jsx       # side panel shown on node click
│   │   ├── Legend.jsx
│   │   └── SearchFilter.jsx
│   └── styles/
│       └── index.css
├── index.html
├── package.json
└── vite.config.js
```

## Color / shape palette by node type

Keep this consistent so the diagram is scannable at a glance:

| Type | Color | Shape hint |
|---|---|---|
| `restEntry` / `ajaxEntry` / `shortcodeEntry` / `adminPageEntry` / `cronEntry` / `blockEntry` | Blue (`#3b82f6`) | Rounded rectangle, bold border — these are "doors into the plugin" |
| `action` | Purple (`#8b5cf6`) | Hexagon or diamond-ish |
| `filter` | Violet (`#a78bfa`) | Hexagon, dashed border (filters transform, don't just notify) |
| `function` / `class` | Slate (`#64748b`) | Plain rectangle |
| `dbTable` | Green (`#22c55e`) | Cylinder-style (use a custom SVG shape) |
| `option` / `transient` | Amber (`#f59e0b`) | Small pill |
| `asset` | Pink (`#ec4899`) | Rectangle with a small icon |

Entry nodes (blue) should visually read as the "start" of each chain — put them at the leftmost column in the layout.

## Layout

Use `dagre` (simplest) for an automatic left-to-right layered layout:

```bash
npm install dagre
```

```js
// src/layout/autoLayout.js
import dagre from 'dagre';

export function layoutElements(nodes, edges, direction = 'LR') {
  const g = new dagre.graphlib.Graph();
  g.setDefaultEdgeLabel(() => ({}));
  g.setGraph({ rankdir: direction, nodesep: 60, ranksep: 120 });

  nodes.forEach((n) => g.setNode(n.id, { width: 220, height: 60 }));
  edges.forEach((e) => g.setEdge(e.source, e.target));

  dagre.layout(g);

  return {
    nodes: nodes.map((n) => {
      const { x, y } = g.node(n.id);
      return { ...n, position: { x, y } };
    }),
    edges,
  };
}
```

Group by entry surface: if the plugin has many entry points, either run layout per-subgraph (one dagre pass per entry chain, stacked vertically with spacing) or add a `parentNode`/grouping node per entry surface using React Flow's sub-flow / group node support, collapsible on click.

## Example custom node component

```jsx
// src/nodes/ActionNode.jsx
import { Handle, Position } from '@xyflow/react';

export default function ActionNode({ data }) {
  return (
    <div style={{
      background: '#8b5cf6', color: 'white', padding: '8px 12px',
      borderRadius: 8, fontSize: 12, fontWeight: 600, minWidth: 160,
    }}>
      <Handle type="target" position={Position.Left} />
      {data.label}
      <Handle type="source" position={Position.Right} />
    </div>
  );
}
```

Register it in `src/nodes/index.js`:
```js
export const nodeTypes = {
  action: ActionNode,
  filter: FilterNode,
  restEntry: RestEntryNode,
  // ...one per type in the palette table above
};
```

## Detail panel on click

```jsx
function onNodeClick(_, node) {
  setSelectedNode(node);
}
// <ReactFlow nodeTypes={nodeTypes} onNodeClick={onNodeClick} ... />
```

The `DetailPanel` should render `node.data.file`, `node.data.line`, `node.data.description`, and `node.data.codeSnippet` (in a `<pre><code>` block — a lightweight syntax highlighter like `prism-react-renderer` is a nice-to-have, not required).

## Required top-level pieces

```jsx
<ReactFlow
  nodes={nodes}
  edges={edges}
  nodeTypes={nodeTypes}
  onNodeClick={onNodeClick}
  fitView
>
  <Background />
  <Controls />
  <MiniMap nodeColor={(n) => paletteFor(n.type)} />
</ReactFlow>
```

Add `Legend` (static list mapping color → type) and `SearchFilter` (text input that dims/hides non-matching nodes by label or type) as overlay panels using React Flow's `<Panel position="top-left">`.

## Verify before handoff

```bash
npm install
npm run build
```

Fix any build errors before delivering. If `npm run build` isn't practical in the current environment, at minimum run `npm run dev` and confirm no console errors on load.
