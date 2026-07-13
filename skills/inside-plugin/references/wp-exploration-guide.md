# WordPress Plugin Exploration Guide

Use this as a checklist and grep cookbook when auditing a plugin. Work file-by-file, but keep a running structured model as you go — don't try to hold it all in your head.

## 1. Find the entry point

The main plugin file has a header comment block like:

```php
/**
 * Plugin Name: Something
 * Description: ...
 * Version: 1.0.0
 */
```

Find it with:
```bash
grep -rl "Plugin Name:" --include="*.php" .
```

From there, trace every `require`, `require_once`, `include`, `include_once`, and any autoloader (`spl_autoload_register`, Composer `vendor/autoload.php`) to know what's actually loaded and in what order.

## 2. Hooks — the backbone of any plugin

Search patterns:
```bash
grep -rn "add_action(" --include="*.php" .
grep -rn "add_filter(" --include="*.php" .
grep -rn "do_action(" --include="*.php" .
grep -rn "apply_filters(" --include="*.php" .
```

For each match, record:
- Hook name (watch for dynamically built names like `"plugin_{$type}_saved"` — these need special handling, since a single `do_action` call can fan out into many logical hooks)
- Whether it's an action or filter, and whether it's being **registered** (`add_action`/`add_filter`) or **fired** (`do_action`/`apply_filters`)
- Callback (function name, `[$this, 'method']`, closure)
- Priority and accepted-arg count
- File + line

Then **pair up** fires with registrations — this is what turns a flat hook list into an actual flow: a `do_action('plugin_thing_saved')` in file A connects to every `add_action('plugin_thing_saved', ...)` across the whole plugin, wherever they live.

## 3. Entry surfaces (where the outside world enters the plugin)

| Surface | Grep for |
|---|---|
| REST API | `register_rest_route(` |
| AJAX (logged in) | `wp_ajax_` |
| AJAX (logged out) | `wp_ajax_nopriv_` |
| Shortcodes | `add_shortcode(` |
| Admin menu pages | `add_menu_page(`, `add_submenu_page(`, `add_options_page(` |
| Gutenberg blocks | `register_block_type(` |
| Cron jobs | `wp_schedule_event(`, `wp_schedule_single_event(` (then find the matching `add_action` on that hook) |
| WP-CLI commands | `WP_CLI::add_command(` |
| Webhooks/custom endpoints | `add_rewrite_rule(`, `template_redirect` handling, `init` hook checks on `$_GET`/`$_POST` |
| Form handlers | `admin_post_`, `admin_post_nopriv_` |

## 4. Data layer

```bash
grep -rn "dbDelta(" --include="*.php" .
grep -rn "\$wpdb->" --include="*.php" .
grep -rn "register_post_type(" --include="*.php" .
grep -rn "register_taxonomy(" --include="*.php" .
grep -rn "get_option(\|update_option(\|add_option(" --include="*.php" .
grep -rn "get_transient(\|set_transient(" --include="*.php" .
```

Record custom table names, post types, taxonomies, option keys, and transient keys — these become "data" nodes in the diagram that hook chains read from / write to.

## 5. Assets & frontend

```bash
grep -rn "wp_enqueue_script(\|wp_enqueue_style(" --include="*.php" .
grep -rn "wp_localize_script(\|wp_add_inline_script(" --include="*.php" .
```

If there's a `package.json` / `webpack.config.js` / `vite.config.js` in the plugin, note the JS build pipeline separately — that's a second, JS-side flow (e.g. a Gutenberg block's `edit.js`/`save.js`) that's worth its own subgraph if substantial.

## 6. Classes & OOP structure

```bash
grep -rn "^class \|^abstract class \|^final class " --include="*.php" .
```

For plugins built around classes/services, note constructor dependencies and any DI container/service locator pattern — this affects how you group nodes (group by class rather than by file).

## 7. Trace real chains, not just a hook list

The valuable output is chains like:

```
[REST POST /plugin/v1/booking]
  → Booking_Controller::create()
    → apply_filters('plugin_booking_before_save', $data)   [filter — 2 listeners found elsewhere]
    → $wpdb insert into wp_plugin_bookings
    → do_action('plugin_booking_created', $booking_id)     [action — fans out to:]
        → Email_Notifier::on_booking_created()   (sends email)
        → Cache_Buster::on_booking_created()      (clears transient 'plugin_bookings_list')
```

Build one such chain per entry surface found in step 3. This is what becomes the actual graph structure fed into React Flow — not a flat table.

## 8. Output schema (`plugin-flow-data.json`)

Use this shape (React Flow consumes something close to this directly):

```json
{
  "plugin": { "name": "...", "version": "...", "mainFile": "..." },
  "nodes": [
    {
      "id": "entry-rest-booking",
      "type": "restEntry",
      "label": "POST /plugin/v1/booking",
      "file": "includes/class-booking-controller.php",
      "line": 42,
      "description": "Creates a new booking from REST input",
      "codeSnippet": "register_rest_route('plugin/v1', '/booking', [...]);"
    },
    {
      "id": "hook-booking-before-save",
      "type": "filter",
      "label": "plugin_booking_before_save",
      "file": "includes/class-booking-controller.php",
      "line": 55,
      "description": "Filter run on booking data before it's saved",
      "codeSnippet": "apply_filters('plugin_booking_before_save', $data);"
    }
  ],
  "edges": [
    { "id": "e1", "source": "entry-rest-booking", "target": "hook-booking-before-save", "label": "calls" }
  ]
}
```

Node `type` values to standardize on (drives color/shape in Phase 2): `restEntry`, `ajaxEntry`, `shortcodeEntry`, `adminPageEntry`, `cronEntry`, `blockEntry`, `action`, `filter`, `function`, `class`, `dbTable`, `option`, `transient`, `asset`.

## 9. Flag anomalies while you're in there

Note (for the final summary, not the diagram):
- Hooks registered with a callback that doesn't exist / is never defined
- Files that are never `require`d anywhere (dead code)
- Hooks fired but never listened to, or listened to but never fired (dangling)
- Duplicate/conflicting option or table names
