local entity_util = ug_require("::/scripts/entity_util.tl") as EntityUtil
local lineGroupsUtil = ug_require("bailando_line_group_manager_extension::/gui/utils/line_groups.util.tl")
  as LineGroupsUtil

local function updateVehiclesForLines(
  vehicleManagerStateRef: ReactRefT<VehicleManagerState>, addedLineIds: {integer}, removedLineIds: {integer}
): nil
  local state = vehicleManagerStateRef:get()
  local removed: {Engine.Entity: boolean} = {}
  for _, lineId in ipairs(removedLineIds) do
    for _, vehicle in ipairs(api.engine.system.transportVehicleSystem.getLineVehicles(lineId)) do
      removed[vehicle] = true
    end
  end

  local selected: {EntityUtil.EntityAndRevision} = {}
  local unselected: {EntityUtil.EntityAndRevision} = {}
  local listed: {Engine.Entity: boolean} = {}
  local carriers: {Carrier} = {}
  local seenCarriers: {Carrier: boolean} = {}

  local function keepVehicle(vehicle: EntityUtil.EntityAndRevision, target: {EntityUtil.EntityAndRevision})
    local entity = vehicle.entity
    if removed[entity] or entity_util.entityChanged0(vehicle) or not entity_util.isOwnedByPlayer(entity) then
      return
    end

    local transportVehicle: Engine.Component.TransportVehicle = api.engine.getComponent(
      entity, api.type.ComponentType.TRANSPORT_VEHICLE
    )
    if transportVehicle then
      table.insert(target, vehicle)
      listed[entity] = true
      local carrier = transportVehicle.carrier
      if not seenCarriers[carrier] then
        seenCarriers[carrier] = true
        table.insert(carriers, carrier)
      end
    end
  end

  for _, vehicle in ipairs(state.vehicleListEntitiesSelected) do
    keepVehicle(vehicle, selected)
  end
  for _, vehicle in ipairs(state.vehicleListEntitiesUnselected) do
    keepVehicle(vehicle, unselected)
  end
  for _, lineId in ipairs(addedLineIds) do
    for _, vehicle in ipairs(api.engine.system.transportVehicleSystem.getLineVehicles(lineId)) do
      if not listed[vehicle] then
        keepVehicle(entity_util.makeEntityAndRevision(vehicle), selected)
      end
    end
  end

  vehicleManagerStateRef:set(
    {
      vehicleListEntitiesSelected = selected,
      vehicleListEntitiesUnselected = unselected,
      carriers = carriers,
    }
  )
end

local function updateLineVehicles(
  lineId: integer, vehicleManagerStateRef: ReactRefT<VehicleManagerState>, addVehicles: boolean
): nil
  if addVehicles then
    updateVehiclesForLines(vehicleManagerStateRef, {lineId}, {})
  else
    updateVehiclesForLines(vehicleManagerStateRef, {}, {lineId})
  end
end

local function selectGroupLines(
  selectedGroupId: integer,
  lineManagerStateRef: ReactRefT<LineManagerState>,
  vehicleManagerStateRef: ReactRefT<VehicleManagerState>
): nil
  local groupLines: {integer: boolean} = {}
  for _, lineId in ipairs(lineGroupsUtil.getLineIdsForGroup(selectedGroupId)) do
    groupLines[lineId] = true
  end

  local selected: {EntityUtil.EntityAndRevision} = {}
  local unselected: {EntityUtil.EntityAndRevision} = {}
  local selectedLineIds: {integer} = {}
  for _, lineId in ipairs(api.engine.system.lineSystem.getLinesForPlayer(api.engine.util.getPlayer())) do
    local line = entity_util.makeEntityAndRevision(lineId)
    if groupLines[lineId] then
      selected[#selected + 1] = line
      selectedLineIds[#selectedLineIds + 1] = lineId
    else
      unselected[#unselected + 1] = line
    end
  end

  local state = lineManagerStateRef:get()
  local deselectedLineIds: {integer} = {}
  for _, line in ipairs(state.lineListEntitiesSelected) do
    if not groupLines[line.entity] and not entity_util.entityChanged0(line) then
      deselectedLineIds[#deselectedLineIds + 1] = line.entity
    end
  end

  lineManagerStateRef:set(
    {
      lineListEntitiesSelected = selected,
      lineListEntitiesUnselected = unselected,
      depotListEntitiesSelected = state.depotListEntitiesSelected,
      depotListEntitiesUnselected = state.depotListEntitiesUnselected,
    }
  )
  updateVehiclesForLines(vehicleManagerStateRef, selectedLineIds, deselectedLineIds)
end

local function selectLine(
  lineId: integer,
  lineManagerStateRef: ReactRefT<LineManagerState>,
  vehicleManagerStateRef: ReactRefT<VehicleManagerState>
): nil
  local state = lineManagerStateRef:get()
  local selected: {EntityUtil.EntityAndRevision} = {}
  local unselected: {EntityUtil.EntityAndRevision} = {}
  local wasUnselected = false
  for _, line in ipairs(state.lineListEntitiesSelected) do
    selected[#selected + 1] = line
  end
  for _, line in ipairs(state.lineListEntitiesUnselected) do
    if line.entity == lineId then
      selected[#selected + 1] = line
      wasUnselected = true
    else
      unselected[#unselected + 1] = line
    end
  end
  if not wasUnselected then
    return
  end
  lineManagerStateRef:set(
    {
      lineListEntitiesSelected = selected,
      lineListEntitiesUnselected = unselected,
      depotListEntitiesSelected = state.depotListEntitiesSelected,
      depotListEntitiesUnselected = state.depotListEntitiesUnselected,
    }
  )
  updateLineVehicles(lineId, vehicleManagerStateRef, true)
end

local function deselectLine(
  lineId: integer,
  lineManagerStateRef: ReactRefT<LineManagerState>,
  vehicleManagerStateRef: ReactRefT<VehicleManagerState>
): nil
  local state = lineManagerStateRef:get()
  local selected: {EntityUtil.EntityAndRevision} = {}
  local unselected: {EntityUtil.EntityAndRevision} = {}
  local wasSelected = false
  for _, line in ipairs(state.lineListEntitiesUnselected) do
    unselected[#unselected + 1] = line
  end
  for _, line in ipairs(state.lineListEntitiesSelected) do
    if line.entity == lineId then
      unselected[#unselected + 1] = line
      wasSelected = true
    else
      selected[#selected + 1] = line
    end
  end
  lineManagerStateRef:set(
    {
      lineListEntitiesSelected = selected,
      lineListEntitiesUnselected = unselected,
      depotListEntitiesSelected = state.depotListEntitiesSelected,
      depotListEntitiesUnselected = state.depotListEntitiesUnselected,
    }
  )
  if wasSelected then
    updateLineVehicles(lineId, vehicleManagerStateRef, false)
  end
end

local function toggleLineSelection(
  lineId: integer,
  lineManagerStateRef: ReactRefT<LineManagerState>,
  vehicleManagerStateRef: ReactRefT<VehicleManagerState>
): nil
  local state = lineManagerStateRef:get()
  for _, line in ipairs(state.lineListEntitiesSelected) do
    if line.entity == lineId then
      deselectLine(lineId, lineManagerStateRef, vehicleManagerStateRef)
      return
    end
  end
  selectLine(lineId, lineManagerStateRef, vehicleManagerStateRef)
end

return {
  selectGroupLines = selectGroupLines,
  selectLine = selectLine,
  deselectLine = deselectLine,
  toggleLineSelection = toggleLineSelection,
}
