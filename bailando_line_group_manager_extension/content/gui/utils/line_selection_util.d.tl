global record LineSelectionUtil
  selectGroupLines: function(
    selectedGroupId: integer,
    lineManagerStateRef: ReactRefT<LineManagerState>,
    vehicleManagerStateRef: ReactRefT<VehicleManagerState>
  ): nil
  deselectLine: function(
    lineId: integer,
    lineManagerStateRef: ReactRefT<LineManagerState>,
    vehicleManagerStateRef: ReactRefT<VehicleManagerState>
  ): nil
  updateLineVehicles: function(
    lineId: integer,
    vehicleManagerStateRef: ReactRefT<VehicleManagerState>,
    addVehicles: boolean
  ): nil
  toggleLineSelection: function(
    lineId: integer,
    lineManagerStateRef: ReactRefT<LineManagerState>,
    vehicleManagerStateRef: ReactRefT<VehicleManagerState>
  ): nil
end
