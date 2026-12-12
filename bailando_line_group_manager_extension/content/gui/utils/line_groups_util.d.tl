global record LineGroupsUtil
  getAllLineGroupsIds: function(): {integer}
  getLineGroupDisplayName: function(searchedId: integer): string
  getLineIdsForGroup: function(groupId: integer): {integer}
  getLineGroupSize: function(groupId: integer): integer
  getGroupsForLine: function(lineId: integer): {integer: boolean}
end
