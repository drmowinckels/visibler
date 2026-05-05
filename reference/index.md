# Package index

## Read and prepare

Load a Visible CSV and split it into observations, notes, and a span
summary.

- [`read_visible()`](read_visible.md) : Read a Visible app CSV export

- [`prepare_visible()`](prepare_visible.md) : Prepare a Visible export
  for analysis

- [`print(`*`<visible>`*`)`](print.visible.md) :

  Print method for `visible` objects

- [`visible_matrix()`](visible_matrix.md) : Wide cross-tracker matrix

## Bundled data

- [`visible_data`](visible_data.md) : Synthetic Visible app export

## Plotting

Plain ggplot/patchwork helpers paired with each analysis.

- [`plot_anomalies()`](plot_anomalies.md) : Plot anomaly days
- [`plot_burden()`](plot_burden.md) : Plot daily symptom burden
- [`plot_category_counts()`](plot_category_counts.md) : Plot tracker
  volume by category
- [`plot_change_points()`](plot_change_points.md) : Plot detected change
  points
- [`plot_clusters()`](plot_clusters.md) : Plot the tracker dendrogram
- [`plot_compare()`](plot_compare.md) : Plot a two-tracker comparison
- [`plot_correlations()`](plot_correlations.md) : Plot the tracker
  correlation matrix
- [`plot_crashes()`](plot_crashes.md) : Plot crash episodes
- [`plot_cycle_summary()`](plot_cycle_summary.md) : Plot cycle-aligned
  tracker means
- [`plot_envelope()`](plot_envelope.md) : Plot the personal exertion
  envelope
- [`plot_funcap()`](plot_funcap.md) : Plot Funcap functional capacity
- [`plot_pacing()`](plot_pacing.md) : Plot rolling pacing score
- [`plot_pem()`](plot_pem.md) : Plot PEM lag correlations
- [`plot_recovery()`](plot_recovery.md) : Plot recovery trajectories
- [`plot_stability_calendar()`](plot_stability_calendar.md) : Plot the
  stability calendar
- [`plot_tracker()`](plot_tracker.md) : Plot a single-tracker detail
  panel
- [`plot_trends()`](plot_trends.md) : Plot trends over time for the core
  measurements

## Stretches and runs

Find contiguous spans of similar days.

- [`longest_run()`](longest_run.md) :

  Find the longest contiguous run of `TRUE`

- [`rle_episodes()`](rle_episodes.md) : Episodes from a logical flag

- [`stability_stretches()`](stability_stretches.md) : Best and hardest
  stretches of stability

## Volume and snapshots

- [`category_counts()`](category_counts.md) : Tracker volume by category
- [`stability_calendar()`](stability_calendar.md) : Stability calendar
  grid

## Cross-tracker structure

Relationships across many trackers at once.

- [`tracker_correlations()`](tracker_correlations.md) : Correlation
  matrix of trackers
- [`cluster_trackers()`](cluster_trackers.md) : Hierarchical clustering
  of trackers
- [`daily_burden()`](daily_burden.md) : Daily symptom burden
- [`anomaly_days()`](anomaly_days.md) : Anomaly days

## Where things shift

- [`detect_change_points()`](detect_change_points.md) : Detect change
  points in core trackers

## Cycles and capacity

- [`detect_cycles()`](detect_cycles.md) : Detect menstrual cycles
- [`cycle_summary()`](cycle_summary.md) : Tracker means across the
  menstrual cycle
- [`cycle_phases()`](cycle_phases.md) : Standard menstrual cycle phases
- [`funcap_daily()`](funcap_daily.md) : Daily Funcap-27 values by domain

## Pacing and recovery

- [`exertion_trackers()`](exertion_trackers.md) : Default exertion-tag
  tracker names
- [`pem_lag_correlations()`](pem_lag_correlations.md) : PEM lag
  correlations
- [`exertion_envelope()`](exertion_envelope.md) : Personal exertion
  envelope
- [`pacing_score()`](pacing_score.md) : Rolling pacing score
- [`crash_episodes()`](crash_episodes.md) : Crash episodes
- [`recovery_trajectory()`](recovery_trajectory.md) : Recovery
  trajectories around anomaly days

## Look closer

- [`tracker_summary()`](tracker_summary.md) : Single-tracker detail
- [`compare_trackers()`](compare_trackers.md) : Compare two trackers
