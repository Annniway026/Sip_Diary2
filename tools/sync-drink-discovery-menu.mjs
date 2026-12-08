import { readFileSync, writeFileSync } from 'node:fs';

const catalog = JSON.parse(readFileSync(new URL('../godot/data/drinks/menu.json', import.meta.url), 'utf8'));
const preview = new URL('../design/drink-discovery-preview.html', import.meta.url);
const html = readFileSync(preview, 'utf8');
const embedded = /(<script id="game-data" type="application\/json">)[\s\S]*?(<\/script>)/;
if (!embedded.test(html)) throw new Error('The preview has no embedded game data.');

writeFileSync(preview, html.replace(embedded, (section, opening, closing) => {
  const data = JSON.parse(section.slice(opening.length, -closing.length));
  data.drinks = Object.fromEntries(Object.entries(catalog.drinks).map(([id, drink]) => {
    const { source, flavor, ...fields } = drink;
    return [id, fields];
  }));
  data.ingredientNames = catalog.ingredientNames;
  data.garnishIngredients = catalog.garnishIngredients;
  return opening + '\n' + JSON.stringify(data).replaceAll('<', '\\u003c') + '\n' + closing;
}));
