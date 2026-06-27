# WeekendAgent

Procedural weekend countdown — **deterministic skill** (no LLM). Maps to `weekend-agent.sh` from the bash harness spike.

**Exercises:** `when`, `call Tool`, tool scripts (`python3`), agent manifest, `run` entrypoint.

```bs
// WeekendAgent.bs
// BrainScript v0 draft — maps to weekend-agent.sh

config {
    name: "weekend-agent"
    log: "weekend-agent.log"
    max_turns: 15
}

// --- tools (today: plugins/*.sh) ------------------------------------------

tool GetLocalTime {
    description: "Get the current local date and time as an ISO datetime string."
    parameters: {}
    result:
        type: string
    script: python3 """
from datetime import datetime
print(datetime.now().astimezone().isoformat(timespec='seconds'))
"""
}

tool WeekendStart {
    description: "Coming Friday 15:30 local as ISO datetime, or the literal already_weekend."
    parameters: {}
    result:
        type: string
    script: python3 """
from datetime import datetime, timedelta

now = datetime.now().astimezone()
weekday = now.weekday()

if weekday in (5, 6):
    print("already_weekend")
elif weekday == 4:
    target = now.replace(hour=15, minute=30, second=0, microsecond=0)
    print("already_weekend" if now >= target else target.isoformat(timespec="seconds"))
else:
    days = 4 - weekday
    target = (now + timedelta(days=days)).replace(hour=15, minute=30, second=0, microsecond=0)
    print(target.isoformat(timespec="seconds"))
"""
}

tool TimeDiff {
    description: "Human-readable span between two ISO datetimes."
    parameters:
        start_time:
            type: string
            description: "ISO datetime"
        end_time:
            type: string
            description: "ISO datetime"
    result:
        type: string
    script: python3 """
import sys
from datetime import datetime

def parse(iso):
    return datetime.fromisoformat(iso.replace("Z", "+00:00")).astimezone()

def unit(n, singular):
    return f"{n} {singular}{'' if n == 1 else 's'}"

start, end = parse(sys.argv[1]), parse(sys.argv[2])
delta = end - start
if delta.total_seconds() < 0:
    delta = -delta

days, rem = divmod(int(delta.total_seconds()), 86400)
hours, rem = divmod(rem, 3600)
minutes, seconds = divmod(rem, 60)

parts = []
if days:    parts.append(unit(days, "day"))
if hours:   parts.append(unit(hours, "hour"))
if minutes: parts.append(unit(minutes, "minute"))
if seconds or not parts:
    parts.append(unit(seconds, "second"))

print(parts[0] if len(parts) == 1 else ", ".join(parts[:-1]) + " and " + parts[-1])
""" with $start_time $end_time
}

// --- agent + skill --------------------------------------------------------

agent WeekendAgent {
    model: gemma4:e4b
    system: "Execute the assigned skill. Use tools only through skill steps."
    tools: [ GetLocalTime, WeekendStart, TimeDiff ]
    agents: none
    skills: [ time_until_weekend ]
}

skill time_until_weekend() -> string {
    let weekend = call WeekendStart()

    when weekend == "already_weekend" {
        return "It's already weekend!"
    }

    let now = call GetLocalTime()
    let diff = call TimeDiff(start_time: now, end_time: weekend)
    return "Time until weekend: {diff}"
}

// --- entrypoint -----------------------------------------------------------

run WeekendAgent {
    prompt: "How long until weekend (Friday 15:30)?"
    skill: time_until_weekend
    respond: result   // print skill return value to stdout
}
```
