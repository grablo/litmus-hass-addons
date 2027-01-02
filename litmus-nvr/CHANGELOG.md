# Changelog

## 2.15.0

- Collect photos and register them at once: choose a name or a state, then collect photos from the live view (faces that can be registered are marked with a box) or from History, and register them together. State detection is now created in Registry.
- Don't record: a new recording mode for a camera. Detection and actions keep running, and only recording stops. Tapping an alert from such a camera opens its live view.

## 2.14.1

- One download window for all files: registering a face, turning on Apple Home and searching for Zigbee dongles show their progress in the same File Download window. If the files cannot be downloaded because there is no internet connection, the window tells you why and the switch goes back off.
- Fine-tuned detection models are shown with their version (for example 2026.12), and you can keep using a version you have already downloaded.
- Fixed: detection did not work on Linux with a fine-tuned detection model, a new device linked to a subscribed account could not select a fine-tuned model until it was started once, and the device seemed stuck while moving downloaded files to the storage folder.

## 2.14.0

- User-defined communication: a new action sends the data you set to an external device when something is detected, over serial, TCP, UDP, WebSocket or Bluetooth LE, as hex or text. Use it with a USB or Bluetooth relay to switch connected equipment on and off, and add more values to send them after a delay.
- Action failure alerts: if an action fails to run, you get a phone notification, once per problem until it is resolved. Nothing is sent when Device status alerts is off in Settings.
- The Events screen in History has the same tools as the Cards screen: choose a period, several cameras and the photo size, select several events to mark as reviewed or delete at once, and sort oldest first.

## 2.13.0

- Line crossing: draw up to 4 lines on a camera view to detect people, vehicles and animals crossing them, in one direction or both ways. Get an alert or run an action, and see each crossing in History.
- Turn on Count to count crossings by direction and object. See them as a chart in Line crossing statistics on the Live view and download them as a CSV file.
- Line crossing also works in Apple Home and Home Assistant (Litmus NVR integration 1.5.0 or later).

## 2.12.0

- Archive folder: when the storage folder runs low, older recordings move to a folder on a NAS or another drive instead of being deleted. Moved recordings still play. Set it in Settings > Storage.
- Cameras that record 24/7 no longer save a second copy of the same video when something is detected, so the same storage keeps recordings longer.
- The data used to search for people and vehicles takes up almost 50% less space.
- Fixed: a place could not be imported over a place that has cameras (a failed import now restores the original place), and colors looked broken on some cameras on Linux.

## 2.11.0

- Modes: choose which actions run in each mode, switch modes on a schedule, and pause actions for 30 minutes, 1 hour or 3 hours. Fire, fall, smoke and fire alarm actions keep running in every mode.
- Change modes from Apple Home (as the home security system) and from Home Assistant (Litmus NVR integration 1.4.0 or later).
- Choose the file for Play media from a list.
- Settings values, camera names, detection zones and recording schedules now apply without restarting Litmus.
- Fixed: 10-bit and 4:4:4 video was not detected, video the GPU could not decode was not shown, 100% CPU on laptops with two GPUs, and slow responses right after starting.

## 2.10.1

- When a registered state changes, it appears in Events with a photo from that moment.
- Registered states appear in Home Assistant (Litmus NVR integration 1.3.0 or later) and Apple Home, so automations can use them.
- Fixed: events remained after you deleted the recordings for that time.

## 2.10.0

- State detection: register photos of a door or shutter from your recordings, and Litmus tells you whether it is open or closed and can run an action when it changes.
- Vehicles and license plates are now separate switches for each camera. A parked car whose plate was already read is not checked again, which lowers the load.
- Select a face or vehicle while playing a recording to register it on the spot. Registered people can be renamed, and their photos moved to another person.
- Loitering events play from the moment the person came in.
- Fixed: Litmus could occasionally quit when starting or applying settings.
- Fixed: part of a recording could not be played after a short break in the camera video or a jump in the camera clock, and recordings could start earlier on the timeline than the actual video.

## 2.9.3

- On x64 PCs, AI now runs on OpenVINO, on the CPU and on the Intel integrated GPU. The add-on passes the GPU to Litmus, so Auto-select in Settings > Performance can test it and pick it.
- The live view shows only the zones used by detections that are turned on.
- Timeline: fixed playback of a recording still in progress (video stopping, a still frame, a playback error, moving past now). Camera names are now to the left of the bars.
- Fixed: the 2.9.2 add-on contained device software 2.9.1.

## 2.9.2

- In the Performance step of the setup wizard, Litmus tests the CPU and GPUs and picks the fastest AI processor. You can test again anytime with Auto-select in Settings > Performance.
- The place card at the top of Settings shows whether the device is running and lets you start or stop it.
- Changes in Settings and Actions are saved together from the save bar at the bottom of the screen.
- Timeline: the split and full screen buttons moved to the top. All shows only current cameras; pick a deleted camera in the filter to watch its recordings. History opens in the view you last chose.
- Deleting every camera while the device is running stops the device.
- Fixed an issue on PCs with an NVIDIA GPU where video appeared late or cameras reconnected right after starting.
- Fixed a 2-minute gap in recordings after the storage disk was disconnected and reconnected.
- Fixed an issue where the connection check did not find the third stream (such as 720p) of some cameras.

## 2.9.1

- Cameras whose main stream is H.265 can now use the low-resolution stream for AI analysis. Recordings keep the original quality.
- Reduced the load on the device for cameras that see many people.
- New places now use 5 analyses per second by default instead of 10. Places you already use keep their setting.
- Fixed an issue where pasting a full RTSP address when entering a camera manually did not find its low-resolution stream.

## 2.9.0

- Four recording modes: choose 24/7, Motion, or AI detection recording for each camera. In the camera edit screen you can also choose Schedule, which sets the recording mode by day and time. Nothing is recorded outside the times you set.
- Recording without AI: turn off all detections for a camera and only record. A place where no camera uses detection doesn't download AI models.
- When you add a camera, the low-resolution stream for AI analysis (the smallest of 640x360 or higher) is chosen and turned on automatically.
- Home Assistant: event list, storage status and PTZ control (Litmus NVR integration 1.2.0 or later).
- Fixed an issue where cameras were analyzed fewer times per second than set.
- Fixed an issue where a camera whose low-resolution stream was disconnected greatly increased the device load.
- Fixed an issue where recordings made right after Litmus restarted did not play or played from the wrong position.
- Fixed an issue where 24/7 recording stopped for lack of space did not resume after space became available.

## 2.8.1

- Free space alert: you are notified when other files are using the storage and the free space to keep can't be maintained.
- Fixed an issue where Litmus quit unexpectedly when settings were applied.
- Fixed an issue where Litmus quit when an external drive was disconnected during recording.
- Fixed an issue where live view stayed on "Connecting" after settings were applied.
- Fixed an issue where a new action did not run for an event that was already in progress.
- Fixed an issue where a damaged AI model file was not downloaded again and detection stopped.
- Fixed an issue where an error appeared for every event after the account was disconnected.
- Fixed an issue where a storage folder that can't be written to looked like a normal folder.
- Fixed an issue where older recordings were deleted when other files were using the storage.

## 2.8.0

- Fire, fall and loitering detection: detect flames and smoke, people who have fallen, and people who stay in one place for a long time. Events are collected with a photo in the History tab, appear on the timeline, and can send alerts. Fire detection does not replace a smoke or fire alarm.
- Choose detections for each camera: turn person, face, vehicle and animal detection on or off per camera, and choose the areas to watch for each one.
- Fire, fall and loitering sensors in Home Assistant (Litmus NVR integration 1.1.0 or later) and Apple Home, for the detections turned on for each camera.
- Detection boxes appear right away when you play a recording.

## 2.7.0

- Multiple storage folders: add folders on other drives. When a folder is full, recording continues in the next one, and recordings from all folders appear together.
- Export and import a place: save a place's settings and registered faces and plates to one password-protected file, then import it on a new PC.
- Device status alerts: get a phone alert when recording stops because storage is full, a camera disconnects, a storage folder can't be found, or recording fails to start.
- Storage period "No limit", and a choice to delete the oldest recordings or stop recording when storage is full.
- Fixes: a place name changed on the local screen now appears on the remote screen right away, and more.

## 2.6.0

- PTZ camera control: pan, tilt and zoom ONVIF PTZ cameras from the full-screen view, with presets and the home position.
- Share a place: invite family or staff by email to watch live and recorded video and get alerts. You can allow talking and moving the camera for each person.
- More accurate alerts: faces are judged per person and license plates per vehicle.
- Clearer error messages when a camera's password changes or a webhook receiver responds with an error.
- Fixes: memory use no longer grows each time settings are changed, some ONVIF cameras now connect, and more.

## 2.5.0

- Play media and Read text can play on this computer's speaker or on a camera's speaker.
- Device time zone: recordings, alert times and schedules follow your time zone (Home Assistant's time zone is used).
- When the disk is almost full, recording pauses with a notice and resumes when space is freed.
- Alerts you turned off stay off after a restart.
- Fixes: H.265 clip export plays, the timeline opens on the first try, Zigbee device management, opening Litmus at homeassistant.local, and more.

## 2.4.0

- Home Assistant integration: cameras, detection sensors, alerts and recordings in Home Assistant. Turn it on in Litmus › Settings › Integrations, and Litmus appears under Settings › Devices & services › Discovered.
- Apple Home: add each camera to the Home app with its code.
- Two-way audio on cameras that support it.
- Open Litmus in the Home Assistant sidebar without signing in again.
- Watchdog: turn it on to restart the add-on automatically if it stops responding.

## 2.3.1

- Fixes: camera reconnection messages in the error list now appear in your language.

## 2.3.0

- Automatic camera discovery: Add camera lists the cameras found on your network, checks the connection and shows a picture and the resolution.
- Low-resolution video for AI detection to reduce the load on your device. Recordings stay at the original resolution.
- Reconnects when a camera's IP address changes on the same network.
- Improved camera edit screen.
- Fixes: sound alerts include a snapshot; alert snapshots no longer fail while a camera is briefly disconnected.

## 2.2.1

- First release of Litmus NVR.
