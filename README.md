# The Day Hours

A small Swift program that plans a 24-hour day from a list of activities
and reports whether the plan fits, how much time is left over, or by how
much it overruns.

## How it works

Activities are validated `Activity` values (non-empty name, 0–24 hours,
no duplicates) collected into a `DayPlan`. The plan reports its total
hours, the remaining hours in the day, and each activity's share of the
day as a percentage.

The demo uses the original exercise's activities: eating (1h), work or
study (8h), other things (3h), sleeping (8h), time in traffic (3h) and
time for yourself (3h). That totals **26 hours**, so the plan overruns a
24-hour day by 2 hours — the program says exactly that and how much to
trim. (The original version added the 24 hours of the day itself to the
activities and printed 50; the activities are unchanged, but they are
now compared against the hours available.)

## Run

Requires a Swift toolchain (macOS or Linux):

```sh
swift dayhours.swift          # demo with the original activities
swift dayhours.swift --test   # run the built-in self-tests
```

## Example output

```text
My day plan:
  Work or study: 8 hours (33.3% of the day)
  Sleeping: 8 hours (33.3% of the day)
  Other things: 3 hours (12.5% of the day)
  Time in traffic: 3 hours (12.5% of the day)
  Time for yourself: 3 hours (12.5% of the day)
  Eat: 1 hours (4.2% of the day)
Plan needs 26 hours but a day has 24, so it overruns by 2 hours. Trim 2 hours to make it fit.
```

## Author

**Ahmed Farag** — [Portfolio](https://bashmohandes-ahmedgithubio.vercel.app) ·
[GitHub](https://github.com/bashmohandes-ahmed)

## License

MIT — see [LICENSE](LICENSE).
