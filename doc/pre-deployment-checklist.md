# Pre-deployment checklist

Run all checks in each save scenario before releasing the Line Group Manager Extension. This is simple regression test to verify if mod is not in unusable state. The newly implemented features should be additionally tested based on their type.

## Existing save with the mod already enabled

Load a save previously played with the mod enabled.

- [ ] Create a new group and verify it appears in the Line Manager.
- [ ] Add lines to the group using the add-lines button and verify they appear in the group.
- [ ] Add a different line to the group using that line's action button and verify it appears in the group.
- [ ] Remove the group and verify it disappears from the Line Manager.
- [ ] Remove any remaining groups and verify the prompt to create a group appears once the last group is gone.
- [ ] Create a group again and verify it appears in the Line Manager and the prompt disappears.

## New save with the mod enabled

Enable the mod when starting a new game and create lines to test with.

- [ ] Create a new group and verify it appears in the Line Manager.
- [ ] Add lines to the group using the add-lines button and verify they appear in the group.
- [ ] Add a different line to the group using that line's action button and verify it appears in the group.
- [ ] Remove the group and verify it disappears from the Line Manager.
- [ ] Remove any remaining groups and verify the prompt to create a group appears once the last group is gone.
- [ ] Create a group again and verify it appears in the Line Manager and the prompt disappears.

## Existing save that has never used the mod

Enable the mod for a save that was created and played without it, then load the save and use its existing lines.

- [ ] Create a new group and verify it appears in the Line Manager.
- [ ] Add lines to the group using the add-lines button and verify they appear in the group.
- [ ] Add a different line to the group using that line's action button and verify it appears in the group.
- [ ] Remove the group and verify it disappears from the Line Manager.
- [ ] Remove any remaining groups and verify the prompt to create a group appears once the last group is gone.
- [ ] Create a group again and verify it appears in the Line Manager and the prompt disappears.
