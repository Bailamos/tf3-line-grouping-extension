global record LineGroupsUtil
  getAllLineGroupsIds: function(): {integer}
  getLineGroupDisplayName: function(searchedId: integer): string
  getLineIdsForGroup: function(groupId: integer): {integer}
end
