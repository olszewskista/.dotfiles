# Display picker

Deferred idea for section 6.5. `Super + P` would open a Quickshell picker
using the same search, focus and dismissal behavior as the existing pickers.
Keep `Super + Shift + Backspace` as the quick laptop display toggle.

## First version

Read connected outputs and supported modes from Hyprland. Show the current
layout, resolution, refresh rate and scale. Offer only valid choices:

* Laptop only or external only.
* Extend left, right, above or below.
* Mirror when the outputs can share a suitable mode.
* Choose a refresh rate for each output independently. Keep the laptop at
  its preferred 120 Hz by default, regardless of power profile.

Later, add resolution, scaling, rotation and named layouts such as Desk,
Dual and Presentation. Match known displays by manufacturer, model and serial
where possible, since connector names can change across docks.

## Apply and save

1. Snapshot the working layout. Reject layouts without an independent display.
2. Apply at runtime, enabling and verifying the destination before disabling
   the previous screen. Keep the confirmation prompt on a usable output.
3. Revert on errors, cancellation or no confirmation within 15 seconds.
   Rollback must still work if the picker closes. If the old outputs are gone,
   fall back to the laptop panel.
4. Offer **Keep until reload** and **Save permanently**. Only an explicit save
   writes the confirmed layout. Keep hand written rules and recovery logic in
   `monitor.lua`. Load optional saved overrides from `monitor-profiles.lua`
   after the defaults. Validate and atomically replace only that generated file.

Test unplugging a dock during confirmation, reconnecting on another port,
session reloads and mixed scaling before enabling saved profiles.
