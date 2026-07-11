# MemoryBox Roadmap

This list keeps the journal personal first: every memory belongs to a day, the atmosphere helps recall that day, and sharing is always intentional.

## Next: complete the everyday journal

- [ ] **Finish the photo and visual-memory area.** Give it the same framed, welcoming visual language as the date picker and journal composer: a clear empty state, a horizontal memory shelf, larger image previews, and a visible count of photos for the selected day.
- [ ] **Connect to the photo library.** Keep the existing photo-picker flow, add a clear permission and import experience, copy each selected photo into MemoryBox’s private storage, and allow a person to remove a photo without deleting it from their Photos library.
- [ ] **Improve the weather memory.** Replace the placeholder location with an opt-in chosen/current location; save a weather snapshot with each journal day; use historical weather for past dates; and make the room’s sky, lighting, and sound reflect clear, cloudy, rainy, or snowy days. Provide a graceful manual-weather choice when no network or location is available.
- [ ] **Make saved dates easier to revisit.** Highlight days with text, photos, voice, figurines, or trophies in the calendar, and add a “previous memory” / “next memory” control.

## Spatial memories and figurines

- [x] **Create a figurine library.** Let a person choose a small 3D figurine or trophy that represents a selected date, then give it a name and optional note.
- [ ] **Add placement mode.** In an immersive space, let the person pick up a figurine, preview it anywhere in free space, rotate/scale it, and confirm its location with a clear Save placement action.
- [ ] **Restore the setup for that date.** Save each figurine’s journal date, model, and layout. Use a visionOS world anchor for real-room placement, plus the app’s own stored figurine metadata. When a person returns to the same place and opens that date, restore the figurines where they arranged them; otherwise offer a “place in front of me” recovery action.
- [ ] **Add layout editing.** Include Move, Rotate, Delete, Reset layout, and “show only this day’s figurines.” Do not make a saved layout permanent without an explicit save.

## Sharing and other journals

- [ ] **Share a memory safely.** Add a Share button that creates a read-only Memory Card for a selected day: title, approved note excerpt, selected photos, weather, and optional audio. The person chooses exactly what is included before the system share sheet opens for Messages, Mail, or AirDrop.
- [ ] **Share together with friends and family.** Add an optional SharePlay “Memory Together” session so invited people can view the same selected day and its figurines in an immersive space. Sharing must be invite-only and never expose the person’s entire journal by default.
- [ ] **Export a journal archive.** Create an encrypted, app-owned `.memorybox` archive containing entries and selected media, with an export date and journal name.
- [ ] **Load an old or another journal.** Add an Import Journal flow that previews the archive name, date range, and number of memories before offering Merge, Keep Separate, or Replace. Keep separate journals distinct with a journal switcher, so an imported journal cannot silently overwrite current memories.

## Interface refinement

- [ ] **Minimize the trophies and options box by default.** Show a small, quiet tab or trophy icon instead of the full box when the app opens.
- [ ] **Expand on interaction.** A tap, gaze-and-pinch, or hover opens the full trophy/options panel with a short animation; tapping away or choosing Collapse returns it to the minimized state.
- [ ] **Remember the preference.** Save whether the person left the panel open or minimized, but always keep it easy to discover.
- [ ] **Check spatial comfort.** Keep the expanded panel within a comfortable reach and avoid blocking the date picker, photo shelf, or writing area.

## Quality and trust

- [ ] **Add interaction tests.** Cover saving text, importing/removing photos, recording/playback, switching dates, exporting/importing, and restoring figurine layouts.
- [ ] **Add privacy controls.** Provide delete-journal, delete-all-media, export, and sharing confirmations in one clear place.
- [ ] **Test on a real Vision Pro.** Validate hand interactions, world-anchor restoration, microphone permission, visual legibility, and SharePlay with another person.

## Suggested order

1. Photo-library refinement and weather snapshot/location.
2. Journal export/import and journal switcher.
3. Collapsible trophies/options panel.
4. Figurine placement and per-date layouts.
5. Friend-and-family sharing, then live SharePlay.
