# ESP32-C6 thermostat enclosure V3

A snap-fit wall case for the 30-pin DORHEA ESP32-C6 board. One deck screw holds the case with the USB-C ports facing down. The lid has a covered status LED window and no button holes.

![Assembled enclosure on the left and the standard base with its mounting tab, board clips and cable shelf on the right](ESP32-C6-Thermostat-V3-Preview.png)

**Quick start** — Open the [3MF print layout](ESP32-C6-Thermostat-V3-Print.3mf) for the standard base and dual-port lid. Select your printer, build plate and filament before slicing. The file contains geometry only. For a printable reference, see the [one-page assembly guide](ESP32-C6-Thermostat-V3-Guide.pdf).

## Choose one base and one lid

The [standard base](V3-Base.stl) has a 10 mm shelf for an optional cable tie. The [compact base](Optional/V3-Base-Compact.stl) saves 10 mm by omitting the shelf. Both use a single opening across the USB ports, with a low stop beneath the sockets to locate the board. All three lids fit either base.

**Look straight into the USB ports with the screw tab on your right.** The lid names identify the port that stays open.

![Three lids viewed from the USB end, showing both ports open, only the right port open and only the left port open](images/usb-port-options.png)

| Position in render | Open USB-C ports | Lid STL |
| --- | --- | --- |
| Left | Both | [Both ports](V3-Lid-Both-Ports.stl) |
| Center | Right, nearest the screw | [Near screw open](Optional/V3-Lid-Near-Screw-Open.stl) |
| Right | Left, farthest from the screw | [Far from screw open](Optional/V3-Lid-Far-From-Screw-Open.stl) |

## Print the parts

Start with these PLA settings on a Bambu P2S. The STLs use millimeters and come oriented for printing.

| Setting | Starting value |
| --- | --- |
| Orientation | Base flat on its back, lid face down with catches up |
| Scale | 100% |
| Nozzle | 0.4 mm |
| First and subsequent layers | 0.20 mm |
| Walls | 3 loops, Arachne wall generator |
| Infill | 15–20% |
| Supports | Off |

In the slicer preview, check that the first layer covers the LED window completely. Check for four catches on the lid and two spring clips on the base. Let the parts cool flat before removing them. Clear any loose strands from the groove under the cable shelf.

## Fit the board and lid

![Inside of the base and lid, showing the board supports, four lid catches, USB arrow and circular LED recess](images/base-and-lid.png)

1. Disconnect power. Align the USB sockets with the opening and keep the PCB edge just behind the low stop.
2. Slide the board edge opposite the screw tab under the two fixed ledges. Press the edge nearest the tab gently into the two spring clips. Check that the board sits flat and the antenna is clear.
3. Point the USB arrow inside the lid toward the sockets. Press over each catch until the rim sits flush. Check that your plug seats fully.
4. To reach BOOT or RESET, unplug the cable and lift the lid at the shallow notch opposite the screw tab. Release the catches gently.

### Check the status LED

Power the board with the lid fitted and check the LED at its normal brightness. A **0.20 mm membrane** covers the **4.6 mm window**. Leave it intact if the LED is visible.

> [!TIP]
> If the filament color blocks the LED, you can cut out the membrane with a sharp hobby knife. Unplug the cable, remove the lid and place it exterior-side down on a cutting mat. From inside the lid, make light passes around the smallest circular recess and lift out the thin disk. This leaves a permanent opening that can admit dust.

## Secure the cable and mount the case

The standard shelf lets you steady either plug with a cable tie up to **2.5 mm wide and 1.2 mm thick**. Skip the tie steps for the compact base.

![Front view of a tie around the USB plug on the left and rear view of the same tie lying in the shelf groove on the right](images/cable-tie-path.png)

1. **Before mounting**, feed the tie through the center slot from the front. Leave the locking head on the front of the shelf.
2. Run the tail along the back groove toward the port you plan to use. Bring it back to the front through the outer notch on that side. The groove lets the case sit flat against the wall.
3. Mount the case in a dry, sheltered spot with the **USB ports down**. Use one deck screw that fits the 5 mm clearance hole and 10 mm, 90° countersink. Tighten only enough to keep the case from rotating.
4. Fully insert the plug. Wrap the tie over the rigid plug housing, feed it through the locking head and snug it gently. If it pulls the plug sideways or down, leave it off. Trim the tail once the plug sits straight.
5. Check the status LED and confirm Zigbee communication after mounting.

The tie has no load rating. Support any hanging cable separately. The case is unsealed, even with a single-port lid. Keep it away from splashes, condensation and excessive heat.

## Fit and dimensions

The printed V3 case fit was verified with the **30-pin DORHEA ESP32-C6 without GPIO headers**. The design assumes a bare underside. For another board, check the antenna, USB and LED positions as well as the board dimensions.

| Measurement | Dimensions |
| --- | --- |
| Standard case with screw tab and shelf | 68.40 × 48.02 × 14.60 mm |
| Compact case with screw tab | 58.40 × 48.02 × 14.60 mm |
| Body with lid, excluding tab and shelf | 58.40 × 33.44 × 14.60 mm |
| Board including antenna | 52.40 × 28.20 mm |
| Length including antenna and USB overhang | 53.10 mm |
| PCB thickness | 1.60 mm |
| Total board height | Approximately 4.80 mm |

The CAD checks used a simplified board and straight plugs with 13.4 × 8.0 mm housings. Check your own cable for clearance. Each STL was checked for a single closed solid. The lid catches and board clips intentionally contact their mating surfaces.

## Customize the model

Open the [OpenSCAD source](Source/ESP32-C6-Thermostat-V3.scad). Set the options below, render with **F6** and export the selected part as an STL.

| Parameter | Effect |
| --- | --- |
| `part` | Choose `"base"` or `"lid"` for export. Use `"assembly"` or `"exploded"` for inspection. |
| `access` | Set to `"both"`, `"near"` or `"far"` for the ports to leave open. |
| `cable_shelf` | Set to `false` for the compact base. |
| `draw` | Set to `0` to reduce the force pulling the lid against the base if the catches are too tight. |
