# Pre-deployment checklist

Run all checks in each save scenario before releasing the Line Group Manager Extension. Use at least two lines with distinct names in each save.

## Existing save with the mod already enabled

Load a save previously played with the mod enabled.

- [x] Add lines to the group using the add-lines button and verify they appear in the group.
- [x] Add a different line to the group using that line's action button and verify it appears in the group.
- [x] Remove the group and verify it disappears from the Line Manager.
- [x] Remove any remaining groups and verify the prompt to create a group appears once the last group is gone.
- [x] Create a group again and verify it appears in the Line Manager and the prompt disappears.
- [x] Confirm no errors in debug console.

## New save with the mod enabled

Enable the mod when starting a new game and create lines to test with.

- [x] Create a new group and verify it appears in the Line Manager.
- [x] Add a line using the add-lines button and verify it appears in the group.
- [x] Add a different line to the group using that line's action button and verify it appears in the group.
- [x] Remove the group and verify it disappears from the Line Manager.
- [x] Remove any remaining groups and verify the prompt to create a group appears once the last group is gone.

## Existing save that has never used the mod

Enable the mod for a save that was created and played without it, then load the save and use its existing lines.

- [x] Create a new group and verify it appears in the Line Manager.
- [x] Add a line using the add-lines button and verify it appears in the group.
- [x] Add a different line to the group using that line's action button and verify it appears in the group.
- [x] Remove the group and verify it disappears from the Line Manager.
- [x] Remove any remaining groups and verify the prompt to create a group appears once the last group is gone.
- [x] Create a group again and verify it appears in the Line Manager and the prompt disappears.

## Revision 6 checks for each save

- [x] Create two groups with distinct names. In **Add line to group**, search for part of a line name and verify that clearing the search restores all available lines.
- [x] Add a matching line. Open **Assign line to group** on its row in the Line Manager and verify that the first group is hidden.
- [x] Search for the second group by name and select it. Verify the popup closes and the line appears in both groups.

## Update docs

- [x] Update screenshots in `bailando_line_group_manager_extension/_metadata`
- [x] Update description.html in `bailando_line_group_manager_extension/_metadata`
- [x] Update revision in `bailando_line_group_manager_extension/mod.json`
