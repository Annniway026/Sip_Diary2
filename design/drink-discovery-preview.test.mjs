import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';
import { createContext, runInContext } from 'node:vm';

const page = readFileSync(new URL('./drink-discovery-preview.html', import.meta.url), 'utf8');
const data = page.match(/<script id="game-data" type="application\/json">([\s\S]*?)<\/script>/)[1];
const script = page.match(/<script>([\s\S]*?)<\/script>/)[1];
const catalog = JSON.parse(readFileSync(new URL('../godot/data/drinks/menu.json', import.meta.url), 'utf8'));

test('every drink has valid dialogue tags and the preview uses the same catalog', () => {
  const embedded = JSON.parse(data);
  assert.equal(catalog.schemaVersion, 2);
  assert.deepEqual(Object.keys(embedded.drinks), Object.keys(catalog.drinks));
  assert.deepEqual(embedded.ingredientNames, catalog.ingredientNames);
  assert.deepEqual(embedded.garnishIngredients, catalog.garnishIngredients);
  for (const [id, drink] of Object.entries(catalog.drinks)) {
    const { flavors, strength, baseSpirit } = drink.dialogueTags;
    assert.ok(Array.isArray(flavors) && flavors.length, id + ' needs flavor tags');
    assert.ok(flavors.every(tag => /^[a-z]+(?:-[a-z]+)*$/.test(tag)), id + ' contains invalid flavor tags');
    assert.equal(new Set(flavors).size, flavors.length, id + ' repeats a flavor tag');
    assert.equal(typeof drink.alcoholFree, 'boolean', id + ' needs an alcohol-free flag');
    if (drink.alcoholFree) {
      assert.equal(strength, 'alcohol-free', id);
      assert.equal(baseSpirit, 'none', id);
    } else {
      assert.ok(['light', 'medium', 'strong'].includes(strength), id + ' has invalid strength');
      assert.ok(Object.hasOwn(catalog.ingredientNames, baseSpirit) && Object.hasOwn(drink.recipe, baseSpirit), id + ' has invalid base spirit');
    }
    const { source, flavor, ...fields } = drink;
    assert.deepEqual(embedded.drinks[id], fields, id + ' differs in the standalone preview');
  }
});

function preview() {
  function node(tagName = 'DIV') {
    return {
      tagName, children: [], value: '', style: {},
      append(...children) { this.children.push(...children); },
      replaceChildren() { this.children.length = 0; },
      add(option) { if (!this.value) this.value = option.value; },
      contains() { return false; },
      click() { if (!this.disabled) this.onclick?.(); }
    };
  }
  const nodes = new Map([...page.matchAll(/ id="([\w-]+)"/g)].map(([, id]) => [id, node()]));
  nodes.get('game-data').textContent = data;
  const listeners = new Map();
  const document = {
    createElement: node,
    getElementById(id) { return nodes.get(id) ?? nodes.get('choices').children.find(child => child.id === id); },
    addEventListener(type, listener) { listeners.set(type, listener); }
  };
  const context = createContext({
    document, performance, setInterval() {},
    Option: function Option(text, value) { this.value = value; }
  });
  runInContext(script, context);
  return {
    run: source => runInContext(source, context),
    key(key) { listeners.get('keydown')({key, target:node(), preventDefault() {}}); }
  };
}

test('ordered clues move from flavor to strength to base even with flavors left', () => {
  const {run, key} = preview();
  run("$('day').value = '7'; start(); state.target = 'mojito';");
  key('e');
  key('r');
  key('r');
  assert.equal(run("state.clues.map(hint => hint.type).join(',')"), 'flavor,strength,base');
  key('r');
  assert.equal(run("state.clues.at(-1).type"), 'name');
  assert.equal(run("Boolean($('ask'))"), false);
  key('r');
  assert.equal(run('state.asks'), 3);
});

test('a guest who names a cocktail immediately cannot be asked again', () => {
  const {run, key} = preview();
  run("state.target = 'gin'; history = Array.from({length:2}, () => ({person:'nico', served:'gin'}));");
  key('e');
  assert.equal(run('state.clues[0].type'), 'name');
  assert.equal(run("Boolean($('ask'))"), false);
  key('r');
  run('ask()');
  assert.equal(run('state.asks'), 0);
  assert.equal(run('patience()'), 110);
  assert.equal(run("Boolean($('accept'))"), true);
});

test('a nonalcoholic order states the requirement first and can narrow by flavor', () => {
  const {run, key} = preview();
  run(`
    drinks.testMocktail = {...drinks.water, name:'Test Mocktail', dialogueTags:{...drinks.water.dialogueTags, flavors:['mint']}};
    state.menu.push('testMocktail');
    state.target = 'testMocktail';
    history = Array.from({length:2}, () => ({person:'nico', served:'water'}));
  `);
  key('e');
  assert.equal(run("state.menu.filter(id => fits(id, state.clues[0])).join(',')"), 'water,testMocktail');
  assert.equal(run('state.clues[0].type'), 'restriction');
  key('r');
  assert.equal(run('state.clues[1].type'), 'flavor');
  assert.equal(run("state.menu.filter(id => state.clues.every(hint => fits(id, hint))).join(',')"), 'testMocktail');
});

test('the medium strength clue comes from the catalog and excludes light drinks', () => {
  const {run, key} = preview();
  run("$('day').value = '3'; start(); state.target = 'margarita';");
  key('e');
  key('r');
  assert.equal(run('state.clues[1].id'), 'strength:medium');
  assert.equal(run("fits('daiquiri', state.clues[1])"), false);
});
