import { toTitleCase } from 'common/string';

import { useBackend } from '../../backend';
import { NoticeBox, Section, Stack, Table, Tooltip } from '../../components';

import { getAntagCategories, getShipGroups } from './helpers';
import { AntagGroup, Observable, OrbitData } from './types';
import { OrbitSection } from './OrbitSection';

type ContentSection = {
  content: Observable[];
  key: string;
  title: string;
  color?: string;
  headerColor?: string;
};

export const OrbitContent = (props, context) => {
  const { act, data } = useBackend<OrbitData>(context);
  const { antagonists = [], critical = [] } = data;
  const { searchText, autoObserve, groupByShip } = props;

  let antagGroups: AntagGroup[] = [];
  if (antagonists.length) {
    antagGroups = getAntagCategories(antagonists);
  }

  const crewSections: ContentSection[] = groupByShip
    ? getShipGroups([...data.alive, ...data.dead]).map((group) => ({
        content: group.members,
        key: `ship_${group.key}`,
        title: group.title,
        color: 'good',
        headerColor: group.color,
      }))
    : [
        {
          content: data.alive.sort((a, b) =>
            a.full_name.localeCompare(b.full_name)
          ),
          key: 'alive',
          title: 'Alive',
          color: 'good',
        },
        {
          content: data.dead.sort((a, b) =>
            a.full_name.localeCompare(b.full_name)
          ),
          key: 'dead',
          title: 'Dead',
        },
      ];

  const sections: readonly ContentSection[] = [
    ...crewSections,
    {
      content: data.ghosts.sort((a, b) =>
        a.full_name.localeCompare(b.full_name)
      ),
      key: 'ghosts',
      title: 'Ghosts',
    },
    {
      content: data.ships,
      key: 'ships',
      title: 'Ships',
    },
    {
      content: data.misc,
      key: 'misc',
      title: 'Misc',
    },
    {
      content: data.npcs,
      key: 'npcs',
      title: 'NPCs',
    },
  ];

  return (
    <Section>
      <Stack vertical>
        {critical.map((crit) => (
          <Tooltip content="Click to orbit" key={crit.ref}>
            <NoticeBox
              verticalAlign
              color="purple"
              onClick={() => act('orbit', { ref: crit.ref })}
            >
              <Table>
                <Table.Row>
                  <Table.Cell>{toTitleCase(crit.full_name)}</Table.Cell>
                  <Table.Cell collapsing>{crit.extra}</Table.Cell>
                </Table.Row>
              </Table>
            </NoticeBox>
          </Tooltip>
        ))}

        {antagGroups.map(([title, members]) => (
          <OrbitSection
            color={'bad'}
            key={title}
            section={members}
            title={title}
            searchQuery={searchText}
            autoObserve={autoObserve}
          />
        ))}

        {sections.map((section) => (
          <OrbitSection
            color={section.color}
            headerColor={section.headerColor}
            key={section.key}
            section={section.content}
            title={section.title}
            searchQuery={searchText}
            autoObserve={autoObserve}
          />
        ))}
      </Stack>
    </Section>
  );
};
