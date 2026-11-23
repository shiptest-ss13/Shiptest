import { useBackend, useLocalState } from '../backend';
import { decodeHtmlEntities } from 'common/string';
import {
  Box,
  Button,
  LabeledList,
  Section,
  Table,
  Tabs,
  Divider,
  NumberInput,
  ProgressBar
} from '../components';
import { SKILL_CATEGORIES } from '../constants';
import { Window } from '../layouts';

type SkillMenuData = {
  prefs: string;
  abilities: [AbilityData];
  categories: [SkillCategory];
  maxAbilityLevel: number;
  maxAbilityPoints: number;
  pointsLeft: number;
};

type SkillCategory = {
  name: string;
  skills: [Skill];
};

type Skill = {
  name: string;
  desc: string;
  ref: string;
  reqs: string;
  cost: string;
  selected: boolean;
  canSelect: boolean;
};

type AbilityData = {
  name: string;
  level: number;
  used: number;
};

export const SkillMenu = (props, context) => {
  return (
    <Window width={620} height={620} resizable>
      <Window.Content>
        <SkillMenuContent />
      </Window.Content>
    </Window>
  );
};

const findCatByName = (name: string): SkillCategory => {
  return
}

export const SkillMenuContent = (_, context: any) => {
  const { act, data } = useBackend<SkillMenuData>(context);
  const {
    prefs,
    abilities = [],
    categories = [],
    maxAbilityLevel,
    maxAbilityPoints,
    pointsLeft,
  } = data;
  const [selectedCat: string, setCategory] = useLocalState(
    context,
    'tab',
    categories[0].name
  );

  return (
    <Section
      title="Skill Selection"
      buttons={
        <Tabs>
          {categories.map((category: SkillCategory) => (
            <Tabs.Tab
              key={category.name}
              selected={selectedCat === category.name}
              onClick={() => setCategory(category.name)}
            >
              {category.name}
            </Tabs.Tab>
          ))}
        </Tabs>
      }
    >
      <LabeledList mb={1}>
        <LabeledList.Item label='Points Remaining'>
          <ProgressBar value={pointsLeft} maxValue={maxAbilityPoints}>
            {pointsLeft}/{maxAbilityPoints}
          </ProgressBar>
        </LabeledList.Item>
        <LabeledList.Divider/>
        {abilities.map((ability: AbilityData, i: number) => (
          <LabeledList.Item key={i} label={ability.name}>
            <Button
              icon='minus'
              mr={0.5}
              disabled={ability.level <= 1 || ability.used >= ability.level}
              onClick={() => act('setAbility', {
                delta: -1,
                ability: ability.name,
              })}
            />
            {ability.level}
            <Button
              icon='plus'
              ml={0.5}
              mr={0.5}
              disabled={ability.level >= maxAbilityLevel || pointsLeft < 1}
              onClick={() => act('setAbility', {
                delta: 1,
                ability: ability.name,
              })}
            />
            <ProgressBar
              value={ability.used}
              maxValue={ability.level}
              width={ability.level*3}
            >
              {ability.used || 0}/{ability.level}
            </ProgressBar>
          </LabeledList.Item>
        ))}
      </LabeledList>
      <LabeledList scrollable>
        {categories.find((category) => category.name === selectedCat).skills.map((skill: Skill, i: number) => (
          <>
            <LabeledList.Divider/>
            <LabeledList.Item
              key={i}
              label={skill.name}
              labelColor={SKILL_CATEGORIES.find((cat) => cat.name === selectedCat).color}
            >
              <Box>{skill.desc}</Box>
              {skill.reqs ? <Box>{skill.reqs}</Box> : null}
              <Box mt={1}>
                <Button
                  mr={1}
                  selected={skill.selected}
                  disabled={!skill.canSelect && !skill.selected}
                  onClick={() => act('skillToggle', {
                    skillRef: skill.ref,
                  })}
                >
                  {skill.selected ? "Unselect" : "Select"}
                </Button>
                Cost: {skill.cost}
              </Box>
            </LabeledList.Item>
          </>
        ))}
      </LabeledList>
    </Section>
  );
};
