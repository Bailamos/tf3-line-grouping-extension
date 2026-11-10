global record LineSelectionUtil
  selectGroupLines: function(selectedGroupId: integer, lineManagerStateRef: ReactRefT<LineManagerState>): nil
  deselectLine: function(lineId: integer, lineManagerStateRef: ReactRefT<LineManagerState>): nil
end
