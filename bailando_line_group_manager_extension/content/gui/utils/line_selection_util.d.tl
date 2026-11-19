global record LineSelectionUtil
  selectGroupLines: function(
    selectedGroupId: integer,
    lineManagerStateRef: ReactRefT<LineManagerState>,
    vehicleManagerStateRef: ReactRefT<VehicleManagerState>
  ): nil
  selectLine: function(
    lineId: integer,
    lineManagerStateRef: ReactRefT<LineManagerState>,
    vehicleManagerStateRef: ReactRefT<VehicleManagerState>
  ): nil
  deselectLine: function(
    lineId: integer,
    lineManagerStateRef: ReactRefT<LineManagerState>,
    vehicleManagerStateRef: ReactRefT<VehicleManagerState>
  ): nil
  toggleLineSelection: function(
    lineId: integer,
    lineManagerStateRef: ReactRefT<LineManagerState>,
    vehicleManagerStateRef: ReactRefT<VehicleManagerState>
  ): nil
end
