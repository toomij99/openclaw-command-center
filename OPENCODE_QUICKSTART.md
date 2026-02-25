# OpenCode Dashboard Integration — Quick Start

## 🎯 What Was Added

The OpenClaw Command Center dashboard now displays **OpenCode API quota metrics** alongside Claude and Codex quotas.

## 📊 What You'll See

A new **OpenCode** card in the Token Utilization section showing:

```
🌐 OpenCode
   API Usage

Session Usage: 45% used  ████░░░░░░
Weekly Usage:  62% used  ██████░░░░
Tasks Today:   8
```

## ⚡ Quick Setup (2 minutes)

### Step 1: Set Environment Variables

```bash
export OPENCODE_SESSION_USED=45           # Current usage
export OPENCODE_SESSION_LIMIT=100         # Quota limit
export OPENCODE_WEEK_USED=620             # Weekly usage
export OPENCODE_WEEK_LIMIT=1000           # Weekly limit
export OPENCODE_TASKS_TODAY=8             # Tasks completed today
```

### Step 2: Start the Server

```bash
npm start
```

### Step 3: View Dashboard

Open http://localhost:3333 and scroll to **Token Utilization Widget**

You'll see the OpenCode card with live data! 🎉

## 🔄 How It Works

```
Environment Variables
        ↓
    Server (getTokenStats)
        ↓
    SSE Update Stream
        ↓
    Browser (renderQuotas)
        ↓
    Update DOM + Progress Bars
```

## 📝 Configuration Details

| Variable                 | Purpose                   | Default | Example |
| ------------------------ | ------------------------- | ------- | ------- |
| `OPENCODE_SESSION_USED`  | Current session API calls | —       | `45`    |
| `OPENCODE_SESSION_LIMIT` | Total session quota       | `100`   | `100`   |
| `OPENCODE_WEEK_USED`     | Current week API calls    | —       | `620`   |
| `OPENCODE_WEEK_LIMIT`    | Total weekly quota        | `1000`  | `1000`  |
| `OPENCODE_TASKS_TODAY`   | Tasks completed today     | `0`     | `8`     |

## 📍 Where to Set Variables

### Option 1: Shell Exports (Temporary)

```bash
export OPENCODE_SESSION_USED=45
npm start
```

### Option 2: .env File (Persistent)

```bash
# .env
OPENCODE_SESSION_USED=45
OPENCODE_SESSION_LIMIT=100
OPENCODE_WEEK_USED=620
OPENCODE_WEEK_LIMIT=1000
OPENCODE_TASKS_TODAY=8
```

### Option 3: System Environment

```bash
# ~/.bashrc or ~/.zshrc
export OPENCODE_SESSION_USED=45
export OPENCODE_SESSION_LIMIT=100
# ... etc
```

## ✅ Verification

### Check 1: Environment Variables Set?

```bash
env | grep OPENCODE
# Should show all 5 variables
```

### Check 2: API Response Correct?

```bash
curl http://localhost:3333/api/state | jq '.tokenStats.opencode'
# Should show: {"sessionPercent": 45, "weekPercent": 62, "tasksToday": 8}
```

### Check 3: Dashboard Displays Card?

1. Open http://localhost:3333
2. Look for **OpenCode** card (blue 🌐 icon)
3. Verify bars show correct percentages

## 🔧 Real-World Integration

To keep metrics up-to-date from a live API:

```javascript
// Update OpenCode metrics every minute
setInterval(async () => {
  try {
    const response = await fetch("https://api.opencode.ai/quota");
    const quota = await response.json();

    process.env.OPENCODE_SESSION_USED = quota.session.used;
    process.env.OPENCODE_WEEK_USED = quota.week.used;
    process.env.OPENCODE_TASKS_TODAY = quota.tasks_today;

    // Clear state cache to force refresh
    cachedState = null;
  } catch (e) {
    console.error("Failed to fetch OpenCode quota:", e);
  }
}, 60000);
```

## 📚 Full Documentation

See `docs/OPENCODE_INTEGRATION.md` for:

- Complete architecture overview
- Data flow diagrams
- Advanced configuration
- Troubleshooting guide
- Future enhancements

## 🚀 What's Next

Now that OpenCode quotas are displayed, you can:

1. **Monitor Usage:** Watch quota consumption in real-time
2. **Set Alerts:** Add notifications at 80% or 100% (future enhancement)
3. **Track History:** Graph quota usage over time (future enhancement)
4. **Integrate API:** Auto-sync with OpenCode service (see docs)

## 💡 Tips

- **Default Values:** If you omit variables, defaults are `100` for limits
- **Percentage Clamping:** Values > 100% are clamped to 100%
- **Hourly Updates:** Recommended to update metrics every 1-60 minutes
- **Browser Cache:** Refresh page if changes don't appear (Ctrl+Shift+R)

## 📞 Need Help?

1. Check `docs/OPENCODE_INTEGRATION.md` for detailed docs
2. Review git commits: `git log --oneline | head -5`
3. Check browser console for JavaScript errors
4. Check server logs for backend errors

---

**Added:** Feb 25, 2026 | **Commits:** 2 | **Files Changed:** 4 | **Status:** ✅ Ready
