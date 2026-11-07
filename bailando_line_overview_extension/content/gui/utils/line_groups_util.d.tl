global record LineGroupsUtil
  getGroups: function(): {integer}
  getGroupById: function(searchedId: integer): string
  getGroupNameById: function(searchedId: integer): string
  getLinesForGroup: function(groupId: integer): {integer}
end
