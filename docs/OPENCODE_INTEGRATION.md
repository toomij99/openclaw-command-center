# OpenCode Quota Integration Guide

## Overview

The OpenClaw Command Center dashboard now displays OpenCode API quota metrics alongside Claude (Anthropic) and Codex (OpenAI) quotas.

## Architecture

### Frontend Flow

```
Backend (tokenStats)
  → SSE Update
  → app.js renderQuotas()
  → Update HTML elements
```

### Backend Flow

```
Environment Variables
  → getTokenStats()
  → opencode object
  → getFullState()
  → /api/state & SSE
```

## Configuration

### Environment Variables

Set these variables to populate the OpenCode quota card:

```bash
# Session quota tracking
OPENCODE_SESSION_USED=45          # Current session usage (0-limit)
OPENCODE_SESSION_LIMIT=100        # Total session quota (default: 100)

# Weekly quota tracking
OPENCODE_WEEK_USED=620            # Current weekly usage (0-limit)
OPENCODE_WEEK_LIMIT=1000          # Total weekly quota (default: 1000)

# Task tracking
OPENCODE_TASKS_TODAY=8            # Tasks completed in current day
```

### Percentage Calculation

The dashboard automatically converts usage to percentages:

```
Session %  = (OPENCODE_SESSION_USED / OPENCODE_SESSION_LIMIT) × 100
Weekly %   = (OPENCODE_WEEK_USED / OPENCODE_WEEK_LIMIT) × 100
```

**Bounds:** Percentages are clamped to 0-100% regardless of actual values.

## Data Flow

### 1. Server (lib/server.js)

The `getTokenStats()` function reads environment variables and calculates percentages:

```javascript
// Get OpenCode quota data from environment
const opencodeSessionPct = Math.round(
  (parseFloat(process.env.OPENCODE_SESSION_USED || "0") /
   parseFloat(process.env.OPENCODE_SESSION_LIMIT || "100")) * 100
) || 0;

const opencodeWeekPct = Math.round(
  (parseFloat(process.env.OPENCODE_WEEK_USED || "0") /
   parseFloat(process.env.OPENCODE_WEEK_LIMIT || "100")) * 100
) || 0;

const opencodeTasksToday = parseInt(process.env.OPENCODE_TASKS_TODAY || "0", 10);

// Returns...
opencode: {
  sessionPercent: Math.max(0, Math.min(100, opencodeSessionPct)),
  weekPercent: Math.max(0, Math.min(100, opencodeWeekPct)),
  tasksToday: opencodeTasksToday,
}
```

### 2. SSE Stream

The `/api/events` endpoint sends tokenStats updates via Server-Sent Events:

```javascript
{
  "type": "update",
  "data": {
    "tokenStats": {
      "opencode": {
        "sessionPercent": 45,
        "weekPercent": 62,
        "tasksToday": 8
      },
      // ... other quota data
    }
  }
}
```

### 3. Frontend (public/js/app.js)

The `renderQuotas()` function receives updates and updates DOM elements:

```javascript
function renderQuotas() {
  if (!state.tokenStats) return;
  const t = state.tokenStats;

  // OpenCode quotas
  if (t.opencode) {
    setText("opencode-session-pct", t.opencode.sessionPercent || 0);
    setWidth("opencode-session-bar", (t.opencode.sessionPercent || 0) + "%");
    setText("opencode-week-pct", t.opencode.weekPercent || 0);
    setWidth("opencode-week-bar", (t.opencode.weekPercent || 0) + "%");
    setText("opencode-tasks", t.opencode.tasksToday || 0);
  }
}
```

### 4. Dashboard UI (public/index.html)

The OpenCode card displays real-time metrics:

```html
<div class="utilization-card" id="opencode-quota">
  <div class="utilization-header">
    <div class="utilization-icon opencode">🌐</div>
    <div>
      <div class="utilization-title">OpenCode</div>
      <div class="utilization-subtitle">API Usage</div>
    </div>
  </div>
  <div>
    <div class="quota-stats">
      <span>Session Usage</span>
      <span> <span class="quota-value" id="opencode-session-pct">-%</span> used </span>
    </div>
    <div class="quota-bar">
      <div class="quota-bar-fill low" id="opencode-session-bar" style="width: 0%"></div>
    </div>
  </div>
  <!-- Weekly bar... -->
  <div style="margin-top: 16px;">
    <span>Tasks Today</span>
    <span id="opencode-tasks">0</span>
  </div>
</div>
```

## Visual Styling

### CSS Classes

**Icon styling:**

```css
.utilization-icon.opencode {
  background: rgba(100, 200, 255, 0.2); /* Light blue */
}
```

**Progress bar colors (existing):**

- `.quota-bar-fill.low` — Green (< 70%)
- `.quota-bar-fill.medium` — Yellow (70-90%)
- `.quota-bar-fill.high` — Red (> 90%)

To customize the bar color based on percentage, the JavaScript can dynamically add classes:

```javascript
const percent = t.opencode.sessionPercent || 0;
const barEl = document.getElementById("opencode-session-bar");
if (barEl) {
  barEl.className = "quota-bar-fill " + (percent > 90 ? "high" : percent > 70 ? "medium" : "low");
}
```

## Integration Examples

### Example 1: Static Configuration

Set environment variables in `.env` or shell:

```bash
export OPENCODE_SESSION_USED=45
export OPENCODE_SESSION_LIMIT=100
export OPENCODE_WEEK_USED=620
export OPENCODE_WEEK_LIMIT=1000
export OPENCODE_TASKS_TODAY=8

npm start
```

### Example 2: Dynamic Updates

Update environment variables while the server runs (requires restart or mechanism to reload):

```bash
# Terminal 1: Server is running
npm start

# Terminal 2: Update quota (requires server restart or reload mechanism)
export OPENCODE_SESSION_USED=67
# Restart server or trigger reload
```

### Example 3: Integration with OpenCode API

If you have an OpenCode API endpoint, periodically fetch and update environment:

```javascript
// In a cron job or periodic task
const response = await fetch("https://api.opencode.ai/v1/quota");
const quota = await response.json();

process.env.OPENCODE_SESSION_USED = quota.session.used;
process.env.OPENCODE_SESSION_LIMIT = quota.session.limit;
process.env.OPENCODE_WEEK_USED = quota.week.used;
process.env.OPENCODE_WEEK_LIMIT = quota.week.limit;
process.env.OPENCODE_TASKS_TODAY = quota.tasks_today;

// Trigger state cache invalidation to force refresh
cachedState = null;
lastStateUpdate = 0;
```

## Testing

### 1. Verify Environment Variables Are Set

```bash
echo $OPENCODE_SESSION_USED
echo $OPENCODE_WEEK_USED
echo $OPENCODE_TASKS_TODAY
```

### 2. Check API Response

```bash
curl http://localhost:3333/api/state | jq '.tokenStats.opencode'
```

Expected output:

```json
{
  "sessionPercent": 45,
  "weekPercent": 62,
  "tasksToday": 8
}
```

### 3. Check SSE Stream

```bash
curl -N http://localhost:3333/api/events | grep -A5 '"opencode"'
```

Should see updates with opencode quota data.

### 4. Visual Testing

1. Open http://localhost:3333 in browser
2. Scroll to "Token Utilization Widget" section
3. Verify OpenCode card displays:
   - 🌐 icon with blue background
   - Session Usage bar matching sessionPercent
   - Weekly Usage bar matching weekPercent
   - Tasks Today counter

## Troubleshooting

### Card Shows "- %" Values

**Cause:** Environment variables not set or getFullState() caching.

**Solution:**

```bash
# Verify variables are set
env | grep OPENCODE

# Restart server to clear cache
npm start
```

### Progress Bars Not Updating

**Cause:** SSE connection not established or renderQuotas() not called.

**Solution:**

1. Check browser console for errors
2. Verify SSE connection in browser DevTools (Network tab)
3. Check that renderQuotas() is in renderAll() function

### Percentages Show 0% Always

**Cause:** Limit values are 0 or defaults being used incorrectly.

**Solution:**

```bash
# Set explicit limits
export OPENCODE_SESSION_LIMIT=100
export OPENCODE_WEEK_LIMIT=1000

# Verify calculation
node -e "console.log(Math.round(45/100*100))"  # Should output 45
```

## Future Enhancements

Potential improvements for OpenCode integration:

1. **Color Thresholds:** Auto-change bar color based on percentage
   - Green: < 70%
   - Yellow: 70-90%
   - Red: > 90%

2. **Real-time Sync:** Integration with OpenCode API
   - Periodic polling or webhook
   - Automatic percentage calculation

3. **Alerts:** Notify when quota exceeds threshold
   - Toast notifications
   - Sidebar badge

4. **History:** Track quota usage over time
   - Graph of session/weekly trends
   - Predictions of when limits reached

5. **Configuration UI:** Dashboard settings
   - Set quota limits visually
   - Manage OpenCode API key
   - Configure alert thresholds

## File Changes Summary

- **lib/server.js**: Added OpenCode quota calculation in `getTokenStats()`
- **public/index.html**: Added OpenCode utilization card
- **public/js/app.js**: Added `renderQuotas()` function for updates
- **public/css/dashboard.css**: Added `.utilization-icon.opencode` styling

## Support

For issues or questions about the OpenCode integration:

1. Check this guide for configuration
2. Review git commit messages for implementation details
3. Inspect browser console for JavaScript errors
4. Check server logs for backend issues
