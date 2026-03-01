# System-Monitoring-
# 🚀 System Monitor - Quick Start Guide

Get started with System Monitor in just 3 minutes!

---

## ⚡ Installation (Choose One)

### Option 1: Termux (Android) - Recommended

```bash
# Step 1: Install Ruby
pkg install ruby

# Step 2: Make script executable
chmod +x system_monitor.rb

# Step 3: Run it!
ruby system_monitor.rb
```

### Option 2: Linux

```bash
# Step 1: Check Ruby (usually pre-installed)
ruby --version

# Step 2: Run the script
ruby system_monitor.rb
```

---

## 🎯 Quick Commands

### Most Common Uses:

```bash
# Interactive menu (easiest)
ruby system_monitor.rb

# Real-time dashboard (auto-refresh)
ruby system_monitor.rb --realtime

# Quick summary (fastest)
ruby system_monitor.rb --summary

# Export data to JSON
ruby system_monitor.rb --export
```

---

## 📊 What You'll See

### Menu Options Explained:

```
1. Real-Time Dashboard    → Live updating stats (recommended!)
2. Quick Summary          → Fast overview
3. CPU Information        → Processor details
4. Memory Information     → RAM usage
5. Disk Usage            → Storage space
6. Network Statistics    → Data sent/received
7. Battery Status        → Battery level (mobile)
8. Top Processes         → What's using resources
9. Export to JSON        → Save data
0. Exit                  → Close program
```

---

## 💡 Usage Examples

### Example 1: First Time User
```bash
$ ruby system_monitor.rb
# Press 2 for Quick Summary
# See your system at a glance!
```

### Example 2: Monitor Performance
```bash
$ ruby system_monitor.rb --realtime
# Watch CPU and RAM in real-time
# Press Ctrl+C to stop
```

### Example 3: Find Problem Process
```bash
$ ruby system_monitor.rb
# Press 8 for Top Processes
# See which app is using CPU/RAM
```

### Example 4: Check Battery
```bash
$ ruby system_monitor.rb
# Press 7 for Battery Status
# See battery level and health
```

---

## 🎨 What Information You Get

### ✅ Always Available:
- CPU usage (overall + per-core)
- RAM usage and available memory
- Disk space used/free
- System uptime
- Top processes

### ✅ Sometimes Available:
- Battery level (mobile devices)
- CPU temperature (some devices)
- Network statistics
- Swap usage

---

## 🔥 Pro Tips for Beginners

### Tip 1: Start Simple
```bash
# Begin with quick summary
ruby system_monitor.rb -s

# Then try real-time
ruby system_monitor.rb -r
```

### Tip 2: Create Shortcut
```bash
# Add to ~/.bashrc
alias monitor='ruby ~/system_monitor.rb'

# Then just type:
monitor
```

### Tip 3: Best Refresh Rate
```bash
# Fast refresh (1 second) - for debugging
ruby system_monitor.rb -r --interval 1

# Normal refresh (2 seconds) - default
ruby system_monitor.rb -r

# Slow refresh (5 seconds) - for servers
ruby system_monitor.rb -r --interval 5
```

---

## ⚠️ Common Issues & Quick Fixes

### Issue: Script won't run
```bash
# Solution 1: Check Ruby
ruby --version

# Solution 2: Install Ruby
pkg install ruby    # Termux
sudo apt install ruby-full    # Ubuntu

# Solution 3: Make executable
chmod +x system_monitor.rb
```

### Issue: No battery info
```bash
# Solution (Termux only):
pkg install termux-api

# Some devices don't expose battery data
# This is normal
```

### Issue: Permission errors
```bash
# Run without sudo (recommended)
ruby system_monitor.rb

# Don't need root access!
```

### Issue: Colors look weird
```bash
# Use a better terminal
# Termux: Already good!
# Linux: Try gnome-terminal or konsole
```

---

## 📱 Perfect For...

### Daily Tasks:
- ✅ Check if phone is overheating
- ✅ See which app is draining battery
- ✅ Monitor during gaming
- ✅ Check available storage

### Development:
- ✅ Test app performance
- ✅ Find memory leaks
- ✅ Monitor server resources
- ✅ Track build processes

### Learning:
- ✅ Understand system resources
- ✅ Learn Ruby programming
- ✅ Study Linux internals
- ✅ Practice terminal skills

---

## 🎮 Interactive Tutorial

### 5-Minute Walkthrough:

**Minute 1:** Install and run
```bash
ruby system_monitor.rb
```

**Minute 2:** Check CPU
```bash
# Press 3 in menu
# See your processor info
```

**Minute 3:** Check RAM
```bash
# Press 4 in menu
# See memory usage
```

**Minute 4:** Find heavy processes
```bash
# Press 8 in menu
# See top CPU/RAM users
```

**Minute 5:** Real-time monitoring
```bash
# Press 1 in menu
# Watch live updates!
```

---

## 📊 Reading the Output

### Progress Bars:
```
████████████████████░░░░░░░░░░░░░░░░░░░░ 50.0%
Green  = Good (0-50%)
Yellow = Medium (50-70%)
Red    = High (70-100%)
```

### Memory Format:
```
1024 KB   = 1 MB
1024 MB   = 1 GB
4096 KB   = 4 MB
```

### CPU Cores:
```
Core 0: 45%    ← First CPU core
Core 1: 30%    ← Second CPU core
...
```

---

## 🔄 Workflow Recommendations

### For Daily Use:
1. Run quick summary in morning
2. Check battery before heavy tasks
3. Monitor during important work

### For Debugging:
1. Start real-time monitoring
2. Run problematic app
3. Watch resource usage
4. Identify bottleneck

### For Reports:
1. Export stats before task
2. Run your process
3. Export stats after
4. Compare JSON files

---

## ⌨️ Keyboard Shortcuts

In interactive mode:
- Type number → Select option
- Enter → Continue/Next
- Ctrl+C → Stop/Exit

In real-time mode:
- Ctrl+C → Stop monitoring

---

## 🎯 Your First Session

**Step-by-step guide:**

```bash
# 1. Start the tool
ruby system_monitor.rb

# 2. You see the menu
# Type: 2
# Press Enter

# 3. See quick summary
# Note your CPU and RAM usage

# 4. Press Enter to continue

# 5. Try real-time monitoring
# Type: 1
# Press Enter
# Enter refresh interval: 2
# Press Enter

# 6. Watch live updates for 10 seconds
# Press Ctrl+C to stop

# 7. Exit
# Type: 0
# Done! 🎉
```

---

## 📈 Performance Guide

### What's Normal?

**CPU Usage:**
- Idle: 5-15%
- Normal use: 20-40%
- Heavy use: 50-70%
- Gaming: 70-90%

**RAM Usage:**
- Light: 30-50%
- Normal: 50-70%
- Heavy: 70-85%
- Critical: 90%+

**Disk Usage:**
- Healthy: 0-70%
- Warning: 70-85%
- Critical: 85%+

**Battery (Mobile):**
- Good: 100-20%
- Low: 20-10%
- Critical: 10-0%

---

## 🎁 Bonus Features

### Export Stats:
```bash
# Creates JSON file with timestamp
ruby system_monitor.rb -e

# File: system_stats_20240301_150000.json
```

### Custom Refresh:
```bash
# Very fast updates
ruby system_monitor.rb -r --interval 1

# Slower, saves battery
ruby system_monitor.rb -r --interval 10
```

### Help Anytime:
```bash
ruby system_monitor.rb --help
```

---

## 🌟 Next Steps

After mastering the basics:

1. **Learn the code** - It's well-commented!
2. **Customize it** - Change colors, add features
3. **Automate** - Create monitoring scripts
4. **Share** - Help others learn

---

## 💬 Quick Reference Card

```
COMMANDS:
─────────
Interactive:  ruby system_monitor.rb
Real-time:    ruby system_monitor.rb -r
Summary:      ruby system_monitor.rb -s
Export:       ruby system_monitor.rb -e
Help:         ruby system_monitor.rb -h

MENU:
─────
1 → Real-time (best!)
2 → Summary (fastest)
3-8 → Specific info
9 → Export
0 → Exit

TIPS:
─────
• Start with option 2
• Try option 1 for live view
• Use option 8 to find issues
• Press Ctrl+C to stop
```

---

## 🎊 You're Ready!

**Congratulations!** You now know how to:
- ✅ Install and run the monitor
- ✅ Check system resources
- ✅ Find problem processes
- ✅ Monitor in real-time
- ✅ Export data

**Time to start monitoring! 🚀**

```bash
ruby system_monitor.rb
```

---

**Happy Monitoring!** 📊✨

*Remember: Low CPU, plenty of RAM, and a full battery = Happy system!* 😊

---

**Questions?** Check the full README.md for detailed information.

**Want more features?** The code is yours to modify and improve!

---

**Last Updated:** 2024  
**Difficulty:** Beginner-Friendly  
**Setup Time:** 2 minutes  
**Learning Time:** 5 minutes

---
