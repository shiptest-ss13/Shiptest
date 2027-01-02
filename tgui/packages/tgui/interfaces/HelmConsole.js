import { useBackend, useLocalState } from '../backend';
import {
  Button,
  ByondUi,
  LabeledList,
  Section,
  ProgressBar,
  AnimatedNumber,
  Knob,
  LabeledControls,
  NumberInput,
  Divider,
  Box,
  Stack,
} from '../components';
import { Window } from '../layouts';
import { Table } from '../components/Table';
import { decodeHtmlEntities } from 'common/string';
import { toFixed } from '../../common/math';

export const HelmConsole = (_props, context) => {
  const { data } = useBackend(context);
  const { mapRef, isViewer } = data;
  return (
    <Window width={1100} height={708} resizable>
      <div className="HelmConsole__left">
        <Window.Content>
          {!isViewer && <ShipControlContent />}
          {!isViewer && <AutopilotContent />}
          <ShipContent />
        </Window.Content>
      </div>
      <div className="HelmConsole__center">
        <div className="HelmConsole__toolbar">
          {!!data.docked && (
            <div className="NoticeBox">Ship docked to: {data.docked}</div>
          )}
        </div>
        <ByondUi
          className="HelmConsole__map"
          params={{
            id: mapRef,
            type: 'map',
          }}
        />
      </div>
      <div className="HelmConsole__right">
        <Window.Content>
          <SharedContent />
        </Window.Content>
      </div>
    </Window>
  );
};

const SharedContent = (_props, context) => {
  const { act, data } = useBackend(context);
  const {
    isViewer,
    canRename,
    cloaked,
    cloakChargePercent,
    hasCloaking,
    shipInfo = [],
    otherInfo = [],
    outposts,
    jump_points,
    sector,
    jumpable,
    facts,
  } = data;
  return (
    <>
      <Section
        title="Radar"
        buttons={
          hasCloaking ? (
            <>
              <Button
                tooltip="Cloak"
                tooltipPosition="left"
                icon="user-secret"
                selected={cloaked}
                disabled={isViewer}
                onClick={() => act('toggle_cloak')}
              />
              <ProgressBar
                value={cloakChargePercent}
                minValue={0}
                maxValue={100}
                width="72px"
                ranges={{
                  good: [50, Infinity],
                  average: [15, 50],
                  bad: [-Infinity, 15],
                }}
              >
                {toFixed(cloakChargePercent, 1)}%
              </ProgressBar>
            </>
          ) : null
        }
      >
        <Table>
          <Table.Row bold>
            <Table.Cell>Name</Table.Cell>
            {!isViewer && <Table.Cell collapsing>Act</Table.Cell>}
            {!isViewer && <Table.Cell collapsing>Dock</Table.Cell>}
          </Table.Row>
          {otherInfo.map((ship) => (
            <Table.Row key={ship.name}>
              <Table.Cell>
                {ship.hidden
                  ? 'Unidentified ' + ship.object_class
                  : decodeHtmlEntities(ship.name)}
                {!!ship.time_of_day && (
                  <Box color="label" fontSize="11px">
                    Local time: {ship.time_of_day}
                  </Box>
                )}
              </Table.Cell>
              {!isViewer && (
                <Table.Cell collapsing>
                  <Button
                    tooltip="Interact"
                    tooltipPosition="left"
                    icon="circle"
                    disabled={
                      // I hate this so much
                      isViewer
                    }
                    onClick={() =>
                      act('act_overmap', {
                        ship_to_act: ship.ref,
                      })
                    }
                  />
                </Table.Cell>
              )}
              {!isViewer && (
                <Table.Cell collapsing>
                  <Button
                    tooltip="Quick Dock"
                    tooltipPosition="left"
                    icon="anchor"
                    color={'red'}
                    disabled={
                      // I hate this so much
                      isViewer ||
                      data.speed > 0 ||
                      data.docked ||
                      data.docking ||
                      !ship.candock
                    }
                    onClick={() =>
                      act('quick_dock', {
                        ship_to_act: ship.ref,
                      })
                    }
                  />
                </Table.Cell>
              )}
            </Table.Row>
          ))}
        </Table>
      </Section>
      <Section title={'Sector Information'}>
        <LabeledList>
          <LabeledList.Item labelWrap textAlign="center" label="Sector">
            {sector}
          </LabeledList.Item>
        </LabeledList>
        {facts &&
          facts.map((fact) => (
            <Box key={fact} textAlign="center">
              {fact}
            </Box>
          ))}
        <Box textAlign="center">
          {jumpable ? 'Sector can be long-jumped to' : ''}
        </Box>
        <Divider />
        <Table>
          <Table.Row header>
            <Table.Cell fluid>Outpost</Table.Cell>
            <Table.Cell collapsing>Location</Table.Cell>
            {!isViewer && <Table.Cell collapsing />}
          </Table.Row>
          {outposts &&
            outposts.map((outpost) => (
              <Table.Row key={outpost.name} className="candystripe">
                <Table.Cell maxWidth="140px" fluid>
                  {outpost.name}
                </Table.Cell>
                <Table.Cell fluid>
                  X{outpost.x}/Y{outpost.y}
                </Table.Cell>
                {!isViewer && (
                  <Table.Cell collapsing>
                    <AutopilotButton target={outpost.ref} />
                  </Table.Cell>
                )}
              </Table.Row>
            ))}
        </Table>
        <Divider />
        <Table>
          <Table.Row header>
            <Table.Cell fluid>Jump Point</Table.Cell>
            <Table.Cell collapsing>Location</Table.Cell>
            {!isViewer && <Table.Cell collapsing />}
          </Table.Row>
          {jump_points &&
            jump_points.map((point) => (
              <Table.Row key={point.name} className="candystripe">
                <Table.Cell maxWidth="100px" fluid>
                  {point.name}
                </Table.Cell>
                <Table.Cell fluid>
                  X{point.x}/Y{point.y}
                </Table.Cell>
                {!isViewer && (
                  <Table.Cell collapsing>
                    <AutopilotButton target={point.ref} />
                  </Table.Cell>
                )}
              </Table.Row>
            ))}
        </Table>
      </Section>
      <Section
        title={
          <Button.Input
            maxWidth="calc(100% - 2.5em)"
            content={
              <Box
                style={{
                  'overflow': 'hidden',
                  'text-overflow': 'ellipsis',
                  'white-space': 'nowrap',
                }}
              >
                {decodeHtmlEntities(shipInfo.prefixed)}
              </Box>
            }
            currentValue={shipInfo.name}
            disabled={isViewer || !canRename}
            onCommit={(_e, value) =>
              act('rename_ship', {
                newName: value,
              })
            }
          />
        }
        buttons={
          <Button
            tooltip="Refresh Ship Stats"
            tooltipPosition="left"
            icon="sync"
            disabled={isViewer}
            onClick={() => act('reload_ship')}
          />
        }
      >
        <LabeledList>
          <LabeledList.Item label="Class">{shipInfo.class}</LabeledList.Item>
          <LabeledList.Item label="Sensor Range">
            <ProgressBar
              value={shipInfo.sensor_range}
              minValue={1}
              maxValue={8}
            >
              <AnimatedNumber value={shipInfo.sensor_range} />
            </ProgressBar>
          </LabeledList.Item>
          {shipInfo.mass && (
            <LabeledList.Item label="Mass">
              {shipInfo.mass + ' tonnes'}
            </LabeledList.Item>
          )}
        </LabeledList>
      </Section>
    </>
  );
};

const AutopilotButton = (props, context) => {
  const { act, data } = useBackend(context);
  const { target } = props;
  return (
    <Button
      tooltip="Autopilot"
      tooltipPosition="left"
      icon="location-arrow"
      disabled={data.docked || data.docking}
      onClick={() => act('autopilot_object', { target })}
    />
  );
};

const AutopilotContent = (_props, context) => {
  const { act, data } = useBackend(context);
  const { autopilot, autopilotTarget, mapSize } = data;
  const flyable = !data.docking && !data.docked;
  const [destX, setDestX] = useLocalState(context, 'autopilotX', 1);
  const [destY, setDestY] = useLocalState(context, 'autopilotY', 1);
  return (
    <Section
      title="Autopilot"
      buttons={
        <>
          <Button
            tooltip={autopilot ? 'Change destination' : 'Engage'}
            tooltipPosition="left"
            icon="location-arrow"
            disabled={!flyable}
            onClick={() => act('autopilot_coords', { x: destX, y: destY })}
          />
          <Button
            tooltip="Disengage"
            tooltipPosition="left"
            icon="power-off"
            color={autopilot ? 'good' : undefined}
            disabled={!autopilot}
            onClick={() => act('autopilot_disengage')}
          />
        </>
      }
    >
      <LabeledList>
        <LabeledList.Item label="Destination">
          {autopilot ? autopilotTarget : 'None'}
        </LabeledList.Item>
      </LabeledList>
      <Stack align="center" mt={1}>
        <Stack.Item>X</Stack.Item>
        <Stack.Item grow basis={0}>
          <NumberInput
            fluid
            value={destX}
            minValue={1}
            maxValue={mapSize}
            step={1}
            onChange={(e, value) => setDestX(value)}
          />
        </Stack.Item>
        <Stack.Item>Y</Stack.Item>
        <Stack.Item grow basis={0}>
          <NumberInput
            fluid
            value={destY}
            minValue={1}
            maxValue={mapSize}
            step={1}
            onChange={(e, value) => setDestY(value)}
          />
        </Stack.Item>
      </Stack>
    </Section>
  );
};

// Content included on helms when they're controlling ships
const ShipContent = (_props, context) => {
  const { act, data } = useBackend(context);
  const {
    isViewer,
    engineInfo,
    estThrust,
    burnPercentage,
    speed,
    heading,
    sector,
    eta,
    x,
    y,
  } = data;
  return (
    <>
      <Section title="Velocity">
        <LabeledList>
          <LabeledList.Item label="Speed">
            <ProgressBar
              ranges={{
                good: [0, 4],
                average: [4, 7],
                bad: [7, Infinity],
              }}
              maxValue={10}
              value={speed}
            >
              <AnimatedNumber
                value={speed}
                format={(value) => value.toFixed(1)}
              />
              Gm/s
            </ProgressBar>
          </LabeledList.Item>
          <LabeledList.Item label="Heading">
            <AnimatedNumber value={heading} />
          </LabeledList.Item>
          <LabeledList.Item label="Position">
            X
            <AnimatedNumber value={x} />
            /Y
            <AnimatedNumber value={y} />
          </LabeledList.Item>
          <LabeledList.Item label="ETA">
            <AnimatedNumber value={eta} />
          </LabeledList.Item>
        </LabeledList>
      </Section>
      <Section
        title="Engines"
        buttons={
          <Button
            tooltip="Refresh Engine"
            tooltipPosition="left"
            icon="sync"
            disabled={isViewer}
            onClick={() => act('reload_engines')}
          />
        }
      >
        <Table>
          <Table.Row bold>
            <Table.Cell collapsing>Name</Table.Cell>
            <Table.Cell fluid>Fuel</Table.Cell>
          </Table.Row>
          {engineInfo &&
            engineInfo.map((engine) => (
              <Table.Row key={engine.name} className="candystripe">
                <Table.Cell collapsing>
                  <Button
                    content={
                      engine.name.len < 14
                        ? engine.name
                        : engine.name.slice(0, 10) + '...'
                    }
                    color={engine.enabled && 'good'}
                    icon={engine.enabled ? 'toggle-on' : 'toggle-off'}
                    disabled={isViewer}
                    tooltip="Toggle Engine"
                    tooltipPosition="right"
                    onClick={() =>
                      act('toggle_engine', {
                        engine: engine.ref,
                      })
                    }
                  />
                </Table.Cell>
                <Table.Cell fluid>
                  {!!engine.maxFuel && (
                    <ProgressBar
                      fluid
                      ranges={{
                        good: [50, Infinity],
                        average: [25, 50],
                        bad: [-Infinity, 25],
                      }}
                      maxValue={engine.maxFuel}
                      minValue={0}
                      value={engine.fuel}
                    >
                      <AnimatedNumber
                        value={(engine.fuel / engine.maxFuel) * 100}
                        format={(value) => Math.round(value)}
                      />
                      %
                    </ProgressBar>
                  )}
                </Table.Cell>
              </Table.Row>
            ))}
          <Table.Row>
            <Table.Cell>Max thrust per second:</Table.Cell>
            <Table.Cell>
              <AnimatedNumber
                value={estThrust * 500}
                format={(value) => value.toFixed(2)}
              />
              Gm/s²
            </Table.Cell>
          </Table.Row>
        </Table>
      </Section>
    </>
  );
};

// Arrow directional controls
const ShipControlContent = (_props, context) => {
  const { act, data } = useBackend(context);
  const {
    calibrating,
    aiControls,
    aiUser,
    burnDirection,
    burnPercentage,
    speed,
    estThrust,
    autopilot,
  } = data;
  let flyable = !data.docking && !data.docked;
  const burnColor = autopilot ? 'average' : 'good';
  const manualDirection = autopilot ? 0 : burnDirection;

  //  DIRECTIONS const idea from Lyra as part of their Haven-Urist project
  const DIRECTIONS = {
    north: 1,
    south: 2,
    east: 4,
    west: 8,
    northeast: 1 + 4,
    northwest: 1 + 8,
    southeast: 2 + 4,
    southwest: 2 + 8,
    stop: -1,
  };
  return (
    <Section
      title="Navigation"
      buttons={
        <>
          <Button
            tooltip="Undock"
            tooltipPosition="left"
            icon="sign-out-alt"
            disabled={!data.docked || data.docking}
            onClick={() => act('undock')}
          />
          <Button
            tooltip="Dock in Empty Space"
            tooltipPosition="left"
            icon="sign-in-alt"
            disabled={!flyable}
            onClick={() => act('dock_empty')}
          />
          <Button
            tooltip={calibrating ? 'Cancel Jump' : 'Bluespace Jump'}
            tooltipPosition="left"
            icon={calibrating ? 'times' : 'angle-double-right'}
            color={calibrating ? 'bad' : undefined}
            disabled={!flyable}
            onClick={() => act('bluespace_jump')}
          />
          <Button
            tooltip={aiControls ? 'Disable AI Control' : 'Enable AI Control'}
            tooltipPosition="left"
            icon={aiControls ? 'toggle-on' : 'toggle-off'}
            color={aiControls ? 'green' : 'red'}
            disabled={aiUser}
            onClick={() => act('toggle_ai_control')}
          />
        </>
      }
    >
      <LabeledControls>
        <LabeledControls.Item label="Direction" width={'100%'}>
          <Table collapsing>
            <Table.Row height={1}>
              <Table.Cell width={1}>
                <Button
                  icon="arrow-left"
                  iconRotation={45}
                  mb={1}
                  color={burnDirection === DIRECTIONS.northwest && burnColor}
                  disabled={!flyable}
                  onClick={() =>
                    act('change_heading', {
                      dir: DIRECTIONS.northwest,
                    })
                  }
                />
              </Table.Cell>
              <Table.Cell width={1}>
                <Button
                  icon="arrow-up"
                  mb={1}
                  color={burnDirection === DIRECTIONS.north && burnColor}
                  disabled={!flyable}
                  onClick={() =>
                    act('change_heading', {
                      dir: DIRECTIONS.north,
                    })
                  }
                />
              </Table.Cell>
              <Table.Cell width={1}>
                <Button
                  icon="arrow-right"
                  iconRotation={-45}
                  mb={1}
                  color={burnDirection === DIRECTIONS.northeast && burnColor}
                  disabled={!flyable}
                  onClick={() =>
                    act('change_heading', {
                      dir: DIRECTIONS.northeast,
                    })
                  }
                />
              </Table.Cell>
            </Table.Row>
            <Table.Row height={1}>
              <Table.Cell width={1}>
                <Button
                  icon="arrow-left"
                  mb={1}
                  color={burnDirection === DIRECTIONS.west && burnColor}
                  disabled={!flyable}
                  onClick={() =>
                    act('change_heading', {
                      dir: DIRECTIONS.west,
                    })
                  }
                />
              </Table.Cell>
              <Table.Cell width={1}>
                <Button
                  tooltip={manualDirection === 0 ? 'Slow down' : 'Stop thrust'}
                  icon={
                    manualDirection === 0 || manualDirection === DIRECTIONS.stop
                      ? 'stop'
                      : 'pause'
                  }
                  mb={1}
                  color={burnDirection === DIRECTIONS.stop && burnColor}
                  disabled={!flyable || (manualDirection === 0 && !speed)}
                  onClick={() => act('stop')}
                />
              </Table.Cell>
              <Table.Cell width={1}>
                <Button
                  icon="arrow-right"
                  mb={1}
                  color={burnDirection === DIRECTIONS.east && burnColor}
                  disabled={!flyable}
                  onClick={() =>
                    act('change_heading', {
                      dir: DIRECTIONS.east,
                    })
                  }
                />
              </Table.Cell>
            </Table.Row>
            <Table.Row height={1}>
              <Table.Cell width={1}>
                <Button
                  icon="arrow-left"
                  iconRotation={-45}
                  mb={1}
                  color={burnDirection === DIRECTIONS.southwest && burnColor}
                  disabled={!flyable}
                  onClick={() =>
                    act('change_heading', {
                      dir: DIRECTIONS.southwest,
                    })
                  }
                />
              </Table.Cell>
              <Table.Cell width={1}>
                <Button
                  icon="arrow-down"
                  mb={1}
                  color={burnDirection === DIRECTIONS.south && burnColor}
                  disabled={!flyable}
                  onClick={() =>
                    act('change_heading', {
                      dir: DIRECTIONS.south,
                    })
                  }
                />
              </Table.Cell>
              <Table.Cell width={1}>
                <Button
                  icon="arrow-right"
                  iconRotation={45}
                  mb={1}
                  color={burnDirection === DIRECTIONS.southeast && burnColor}
                  disabled={!flyable}
                  onClick={() =>
                    act('change_heading', {
                      dir: DIRECTIONS.southeast,
                    })
                  }
                />
              </Table.Cell>
            </Table.Row>
          </Table>
        </LabeledControls.Item>
        <LabeledControls.Item label="Throttle">
          <Knob
            value={burnPercentage}
            minValue={1}
            step={1}
            maxValue={100}
            size={2}
            unit="%"
            onDrag={(e, value) =>
              act('change_burn_percentage', {
                percentage: value,
              })
            }
            animated
          />
          <NumberInput
            value={(burnPercentage / 100) * estThrust * 500}
            minValue={0.01}
            step={0.01}
            // 5 times a second, 60 seconds in a minute (5 * 60 = 300)
            maxValue={estThrust * 500}
            unit="Gm/s²"
            onDrag={(e, value) =>
              act('change_burn_percentage', {
                percentage: Math.round((value / (estThrust * 500)) * 100),
              })
            }
            format={(value) => value.toFixed(2)}
            animated
            fluid
          />
        </LabeledControls.Item>
      </LabeledControls>
    </Section>
  );
};
