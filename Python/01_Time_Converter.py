"""
01_Time_Converter.py

Given number of minutes, convert it into human-readable form.
Examples:
    130 -> "2 hrs 10 minutes"
    110 -> "1 hr 50 minutes"
"""

def minutes_to_human(total_minutes: int) -> str:
    hours = total_minutes // 60
    minutes = total_minutes % 60

    parts = []

    if hours > 0:
        if hours == 1:
            parts.append("1 hr")
        else:
            parts.append(f"{hours} hrs")

    # If hours = 0, we still want something like "45 minutes"
    if minutes > 0 or hours == 0:
        if minutes == 1:
            parts.append("1 minute")
        else:
            parts.append(f"{minutes} minutes")

    return " ".join(parts)


if __name__ == "__main__":
    # Simple interactive usage
    raw = input("Enter total minutes (integer): ").strip()
    try:
        mins = int(raw)
        print(minutes_to_human(mins))
    except ValueError:
        print("Please enter a valid integer.")
