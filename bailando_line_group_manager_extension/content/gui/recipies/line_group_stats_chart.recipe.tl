local react = ug_require("::/gui/main/react.lua") as React
local builtin = ug_require("::/gui/main/builtin.lua") as Builtin
local color_util = ug_require("::/gui/main/color_util.tl") as ColorUtil
local styleutil = ug_require("::/gui/main/styleutil.tl") as StyleUtil
local lineGroupsUtil = ug_require("bailando_line_group_manager_extension::/gui/utils/line_groups.util.tl")
  as LineGroupsUtil
local entity_util = ug_require("::/scripts/entity_util.tl") as EntityUtil
local defaultColors = api.gui.genericRep.findAndGet("::/gui/main/default_colors.gres").data as DefaultColors
local engine_react_util = ug_require("::/gui/main/engine_react_util.tl") as EngineReactUtil
local balanceChartUtil = ug_require("bailando_line_group_manager_extension::/gui/utils/balance_chart_util.tl")
  as BalanceChartUtil
local financeUtil = ug_require("bailando_line_group_manager_extension::/gui/utils/finance_util.tl") as FinanceUtil

local type ChartTypes = enum
  "BALANCE_CHART"
  "BALANCE_CHART_PER_LINE"
end

local chartHeight = 323

local GroupBalanceBarChart = react.RegisterRecipe(
  "GroupBalanceBarChart",
  function(groupId: integer): TreeNodeId
    local config: ChartConfig = api.type.ChartConfig.new()
    config.count = 5
    config.yStepScale = 1.5
    config.minCount = 1

    local lineGroupAccountChartState: ReactStateT<BalanceChartData> = engine_react_util.useStepState(
      function(): BalanceChartData
        local groupLines = lineGroupsUtil.getLineIdsForGroup(groupId)
        local lineCharts: {ChartResult} = {}
        for _, lineId in ipairs(groupLines) do
          local line = entity_util.makeEntityAndRevision(lineId).entity
          local lineAccountChart = api.engine.util.finance.getAccountChart(line, config)
          lineCharts[#lineCharts + 1] = lineAccountChart
        end

        local lineGroupAccountChart = balanceChartUtil.combineBalanceChartResultsForLines(lineCharts)

        return lineGroupAccountChart
      end
    )

    local lineGroupAccountChart = lineGroupAccountChartState:old()
    local isLineGroupChartEmpty = lineGroupAccountChart.numPotentialGroups == 0

    local chart = builtin.Chart(
      {
        meta = {
          class = "font-scale-body",
          styleSheet = styleutil.makeStyle(
            {
              size = {400, chartHeight},
            }
          ),
        },
        xAxisLabelFormatter = function(value: number): string
          return api.engine.util.chart.getChartLabel(config, math.floor(value), false)
        end,
        yAxisLabelFormatter = function(value: number): string return api.util.formatMoney(math.floor(value)) end,
        xAxisMarkers = lineGroupAccountChart.xMarkers,
        yAxisMarkers = lineGroupAccountChart.yMarkers,
        xAxisMin = lineGroupAccountChart.xMarkers[1],
        xAxisMax = lineGroupAccountChart.xMarkers[#lineGroupAccountChart.xMarkers],
        yAxisMin = 0,
        yAxisMax = math.max(table.unpack(lineGroupAccountChart.yMarkers)),
        series = isLineGroupChartEmpty and {}
          or {
            builtin.Series(
              {
                label = "Income",
                type = "BAR",
                color = color_util.toVec4(defaultColors.Positive),
                lineWidth = 10.0,
                xValues = lineGroupAccountChart.series[1][1],
                yValues = lineGroupAccountChart.series[1][2],
              }
            ),
            builtin.Series(
              {
                label = "Running Costs",
                type = "BAR",
                color = color_util.toVec4(defaultColors.Negative),
                lineWidth = 10.0,
                xValues = lineGroupAccountChart.series[2][1],
                yValues = lineGroupAccountChart.series[2][2],
              }
            ),
          },
      }
    )

    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Vertical,
        children = {chart},
      }
    )
  end
)

local record LineDetails
  name: string
  color: Vec4f
  income: number
  runningCosts: number
end

local function balanceBarRow(
  label: string, amount: number, maxAmount: number, color: Vec4f, amountClass: string
): TreeNodeId
  local fraction: number = 0
  if amount and maxAmount > 0 then
    fraction = math.abs(amount) / maxAmount
  end

  local amountText = amount and financeUtil.formatMoney(amount) or "—"
  return builtin.Component(
    {
      layout = builtin.BoxLayout(
        {
          orientation = builtin.type.Orientation.Horizontal,
          children = {
            builtin.ProgressBar(
              {
                meta = {
                  class = "line-balance-bar",
                  styleSheet = styleutil.makeStyle({size = {-1, 8}, color = color}),
                  tooltip = label .. " " .. amountText,
                },
                value = fraction,
                applyGradient = false,
              }
            ),
            builtin.TextView(
              {
                text = amountText,
                meta = {class = "font-scale-body, line-balance-amount, " .. amountClass},
              }
            ),
          },
        }
      ),
    }
  )
end

local GroupBalanceByLineChart = react.RegisterRecipe(
  "GroupBalanceByLineChart",
  function(groupId: integer, selectedYearState: ReactStateT<integer>): TreeNodeId
    local config: ChartConfig = api.type.ChartConfig.new()
    config.count = 5
    config.yStepScale = 1.5
    config.minCount = 1

    local year = selectedYearState:old()

    local lineDetailsState: ReactStateT<{LineDetails}> = engine_react_util.useStepState(
      function(): {LineDetails}
        local lineDetails: {LineDetails} = {}

        for _, lineId in ipairs(lineGroupsUtil.getLineIdsForGroup(groupId)) do
          local name = api.engine.util.getEntityName(lineId)
          local line = entity_util.makeEntityAndRevision(lineId).entity
          local lineAccountChart = api.engine.util.finance.getAccountChart(line, config)

          if name then
            local colorComponent = api.engine.getComponent(lineId, api.type.ComponentType.COLOR)
              as Engine.Component.Color
            lineDetails[#lineDetails + 1] = {
              name = name,
              color = colorComponent and api.type.Vec4f.new(colorComponent.color, 1)
                or color_util.toVec4(defaultColors.Invisible),
              income = balanceChartUtil.getIncomeForYearFromChart(lineAccountChart, year, config),
              runningCosts = balanceChartUtil.getRunningCostsForYearFromChart(lineAccountChart, year, config),
            }
          end
        end

        -- table.sort(lineDetails, function(a: LineDetails, b: LineDetails): boolean
        --   local costsA = math.abs(a.runningCosts or 0) as number
        --   local costsB = math.abs(b.runningCosts or 0) as number
        --   local balanceA = (a.income or 0) - costsA
        --   local balanceB = (b.income or 0) - costsB
        --   return balanceA > balanceB
        -- end)

        return lineDetails
      end
    )

    local lines = lineDetailsState:old()
    local maxAmount: number = 0
    for _, details in ipairs(lines) do
      local income: number = details.income or 0
      local runningCosts: number = details.runningCosts or 0
      maxAmount = math.max(maxAmount, math.abs(income), math.abs(runningCosts))
    end

    local incomeColor = color_util.toVec4(defaultColors.Positive)
    local costsColor = color_util.toVec4(defaultColors.Negative)
    local rows: {TreeNodeId} = {}

    rows[#rows + 1] = builtin.Component({meta = {class = "line-balance-spacer"}})
    for index, details in ipairs(lines) do
      if index > 1 then
        rows[#rows + 1] = builtin.Component({meta = {class = "line-balance-spacer"}})
      end
      rows[#rows + 1] = builtin.Component(
        {
          meta = {class = "line-balance-row"},
          layout = builtin.BoxLayout(
            {
              orientation = builtin.type.Orientation.Vertical,
              children = {
                builtin.BoxLayout(
                  {
                    orientation = builtin.type.Orientation.Horizontal,
                    children = {
                      builtin.Component(
                        {
                          meta = {
                            class = "color-dot-view, line-balance-color",
                            styleSheet = styleutil.makeStyle({backgroundColor1 = details.color}),
                          },
                        }
                      ),
                      builtin.TextView({text = details.name, meta = {class = "font-scale-body"}}),
                    },
                  }
                ),
                balanceBarRow("Income", details.income, maxAmount, incomeColor, "balance-positive"),
                balanceBarRow("Running Costs", details.runningCosts, maxAmount, costsColor, "balance-negative"),
              },
            }
          ),
        }
      )
    end
    if #rows == 0 then
      rows[1] = builtin.TextView({text = "No lines in this group", meta = {class = "font-scale-body"}})
    end

    local scrollArea = builtin.ScrollArea(
      {
        meta = {
          styleSheet = styleutil.makeStyle({size = {400, chartHeight}}),
        },
        horizontalPolicy = builtin.type.ScrollBarPolicy.AlwaysOff,
        verticalPolicy = builtin.type.ScrollBarPolicy.AsNeeded,
        content = builtin.Component(
          {
            layout = builtin.BoxLayout({orientation = builtin.type.Orientation.Vertical, children = rows}),
          }
        ),
      }
    )

    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Vertical,
        children = {scrollArea},
      }
    )
  end
)

local function chartSelectButton(
  currentSelection: ReactStateT<ChartTypes>, chartType: ChartTypes, iconPath: string, enabled: boolean, tooltip: string
): TreeNodeId
  return builtin.ToggleButton(
    {
      meta = {class = "chart-select-mode", tooltip = tooltip, enabled = enabled},
      content = builtin.ImageView({path = iconPath, scaling = builtin.type.ImageViewScaling.AutoFit}),
      value = currentSelection:old() == chartType and 1 or 0,
      onValueChange = function(_: integer) currentSelection:set(chartType) end,
    }
  )
end

local function selectChartToDisplay(
  selectedChart: ChartTypes, groupId: integer, selectedYearState: ReactStateT<integer>
): TreeNodeId
  if selectedChart == "BALANCE_CHART" then
    return GroupBalanceBarChart(groupId)
  end
  if selectedChart == "BALANCE_CHART_PER_LINE" then
    return GroupBalanceByLineChart(groupId, selectedYearState)
  end

  return GroupBalanceBarChart(groupId)
end

local function yearSelectButton(selectedYearState: ReactStateT<integer>, minYear: integer, maxYear: integer): TreeNodeId
  local year = selectedYearState:old()
  return builtin.BoxLayout(
    {
      orientation = builtin.type.Orientation.Horizontal,
      children = {
        builtin.Button(
          {
            meta = {tooltip = "Previous year"},
            content = builtin.TextView({text = "<", meta = {class = "font-scale-body"}}),
            onClick = function()
              if year - 1 > minYear and year - 1 >= 1900 then
                selectedYearState:set(year - 1)
              end
            end,
          }
        ),
        builtin.TextView(
          {
            text = tostring(year),
            meta = {class = "font-scale-body"},
          }
        ),
        builtin.Button(
          {
            meta = {tooltip = "Next year"},
            content = builtin.TextView({text = ">", meta = {class = "font-scale-body"}}),
            onClick = function()
              if year + 1 <= maxYear then
                selectedYearState:set(year + 1)
              end
            end,
          }
        ),
      },
    }
  )
end

local LineGroupStatChart = react.RegisterRecipe(
  "LineGroupStatChart",
  function(selectedGroupIdState: ReactStateT<integer>): TreeNodeId
    local groupId = selectedGroupIdState:old()
    local isAnyGroupSelected = not (groupId == nil or groupId == -1)
    local selectedChart: ReactStateT<ChartTypes> = react.useState("BALANCE_CHART")

    local gameTime: Engine.Component.GameTime = api.engine.getComponent(
      api.engine.util.getWorld(), api.type.ComponentType.GAME_TIME
    )
    local currentYear = api.engine.util.getCalendarDate(gameTime.gameTime).year
    local selectedYearState: ReactStateT<integer> = react.useState(currentYear)
    local chartType = selectedChart:old()

    local chartActions: {TreeNodeId} = {
      builtin.Component({meta = {class = "horizontal-spacer"}}),
      chartSelectButton(
        selectedChart,
        "BALANCE_CHART",
        "bailando_line_group_manager_extension::/gui/icons/balance_chart.tga",
        isAnyGroupSelected,
        "Show running costs and income for group"
      ),
      chartSelectButton(
        selectedChart,
        "BALANCE_CHART_PER_LINE",
        "bailando_line_group_manager_extension::/gui/icons/stacked_chart.tga",
        isAnyGroupSelected,
        "Show running costs and income for group splitted by line"
      ),
    }

    if chartType == "BALANCE_CHART_PER_LINE" and isAnyGroupSelected then
      table.insert(chartActions, 1, yearSelectButton(selectedYearState, currentYear - 5, currentYear))
    end

    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Vertical,
        children = {
          builtin.Component(
            {
              meta = {class = "actions-top"},
              layout = builtin.BoxLayout(
                {
                  orientation = builtin.type.Orientation.Horizontal,
                  children = chartActions,
                }
              ),
            }
          ),
          builtin.Component({meta = {class = "actions-splitter"}}),
          isAnyGroupSelected and selectChartToDisplay(chartType, groupId, selectedYearState)
            or builtin.TextView(
              {
                text = "Select a group.",
                meta = {
                  class = "font-scale-body, chart-empty-message",
                  styleSheet = styleutil.makeStyle({size = {400, chartHeight}}),
                },
              }
            ),
        },
      }
    )
  end
)

return LineGroupStatChart
