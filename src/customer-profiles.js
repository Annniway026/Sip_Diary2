import nico from './data/customers/nico.json' with { type: 'json' };
import ava from './data/customers/ava.json' with { type: 'json' };
import theo from './data/customers/theo.json' with { type: 'json' };
import iris from './data/customers/iris.json' with { type: 'json' };
import leo from './data/customers/leo.json' with { type: 'json' };
import sora from './data/customers/sora.json' with { type: 'json' };
import milo from './data/customers/milo.json' with { type: 'json' };
import eden from './data/customers/eden.json' with { type: 'json' };
import kai from './data/customers/kai.json' with { type: 'json' };
import noor from './data/customers/noor.json' with { type: 'json' };
import remy from './data/customers/remy.json' with { type: 'json' };
import lena from './data/customers/lena.json' with { type: 'json' };
import oscar from './data/customers/oscar.json' with { type: 'json' };
import yuna from './data/customers/yuna.json' with { type: 'json' };
import felix from './data/customers/felix.json' with { type: 'json' };
import cleo from './data/customers/cleo.json' with { type: 'json' };
import hugo from './data/customers/hugo.json' with { type: 'json' };
import rowan from './data/customers/rowan.json' with { type: 'json' };
import mina from './data/customers/mina.json' with { type: 'json' };
import jules from './data/customers/jules.json' with { type: 'json' };
import walkin from './data/customers/walkin.json' with { type: 'json' };
import schema from './data/customers/profile.schema.json' with { type: 'json' };

export const CUSTOMER_PROFILE_VERSION = 'customer-profiles-v2';

// Dependency-free validation for the keywords used by our checked-in schema.
// Keep the schema and this supported subset together when adding new fields.
function validate(value, rule, path) {
  const types = Array.isArray(rule.type) ? rule.type : [rule.type];
  const matches = type => type === 'null' ? value === null
    : type === 'array' ? Array.isArray(value)
    : type === 'object' ? value !== null && typeof value === 'object' && !Array.isArray(value)
    : type === 'integer' ? Number.isSafeInteger(value) : typeof value === type;
  if (!types.some(matches)) throw new Error(`${path}: expected ${types.join(' or ')}`);
  if (Object.hasOwn(rule, 'const') && value !== rule.const) throw new Error(`${path}: invalid version/value`);
  if (rule.enum && !rule.enum.includes(value)) throw new Error(`${path}: unsupported value`);
  if (typeof value === 'number' && (value < rule.minimum || value > rule.maximum)) throw new Error(`${path}: out of range`);
  if (typeof value === 'string' && (value.length < (rule.minLength || 0) || value.length > rule.maxLength ||
      (rule.pattern && !new RegExp(rule.pattern).test(value)))) throw new Error(`${path}: invalid text`);
  if (Array.isArray(value)) {
    if (value.length > rule.maxItems || (rule.uniqueItems && new Set(value).size !== value.length)) throw new Error(`${path}: invalid list`);
    value.forEach((item, i) => validate(item, rule.items, `${path}[${i}]`));
  } else if (value !== null && typeof value === 'object') {
    for (const key of rule.required || []) if (!Object.hasOwn(value, key)) throw new Error(`${path}.${key}: required`);
    for (const [key, item] of Object.entries(value)) {
      if (!Object.hasOwn(rule.properties, key)) throw new Error(`${path}.${key}: unknown field`);
      validate(item, rule.properties[key], `${path}.${key}`);
    }
  }
}
export function validateCustomerProfile(profile) {
  validate(profile, schema, 'profile');
  const { preferences, ordering, interaction } = profile;
  if (profile.kind === 'regular' && (ordering.arrivalSlot === null || !interaction.publicClue)) {
    throw new Error('Regulars require an arrival slot, preferred-choice policy and public clue');
  }
  if (profile.kind === 'walk_in' && (ordering.arrivalSlot !== null || ordering.requestPolicy !== 'random_menu_choice' || interaction.memory.mentionPolicy !== 'none')) {
    throw new Error('Walk-ins require random menu choice, no reserved slot and no memory mention');
  }
  if (preferences.drinkAffinity.water !== 'preferred') throw new Error('Water must remain preferred so every valid menu has a legal request');
  for (const drink of ['gin', 'whiskey']) {
    if ((preferences.drinkAffinity[drink] === 'restricted') !== preferences.hardRestrictions.alcoholFree) {
      throw new Error('Alcohol restrictions and drink affinities must agree');
    }
  }
  if (preferences.flavorTags.liked.some(tag => preferences.flavorTags.disliked.includes(tag))) throw new Error('Flavor tags cannot be both liked and disliked');
  for (const [name, template] of Object.entries({ request: interaction.requestTemplate, ...interaction.responseTemplates })) {
    const allowed = name === 'request' ? ['memory', 'clue', 'drink'] : ['drink'];
    const rest = template.replace(/\{(memory|clue|drink)\}/g, (token, key) => allowed.includes(key) ? '' : token);
    if (/[{}]/.test(rest)) throw new Error(`Unknown template slot in ${name}`);
    if (name === 'request' && !template.includes('{drink}')) throw new Error('Request template requires a drink slot');
  }
  return profile;
}
function freeze(value) {
  if (value && typeof value === 'object') { Object.values(value).forEach(freeze); Object.freeze(value); }
  return value;
}
export function createCustomerCatalog(profiles) {
  const catalog = {};
  for (const source of profiles) {
    const profile = validateCustomerProfile(structuredClone(source));
    if (Object.hasOwn(catalog, profile.id)) throw new Error(`Duplicate customer ID: ${profile.id}`);
    catalog[profile.id] = profile;
  }
  if (catalog.walkin?.kind !== 'walk_in') throw new Error('Catalog requires the walkin archetype');
  return freeze(catalog);
}
export const CUSTOMER_PROFILES = createCustomerCatalog([rowan, mina, jules, nico, ava, theo, iris, leo, sora, milo, eden, kai, noor, remy, lena, oscar, yuna, felix, cleo, hugo, walkin]);
export function getCustomerProfile(id) {
  if (!Object.hasOwn(CUSTOMER_PROFILES, id)) throw new Error(`Unknown customer profile: ${id}`);
  return CUSTOMER_PROFILES[id];
}
export const profileForOrder = order => getCustomerProfile(order.regularId || 'walkin');
export function matchCustomerPreference(profileId, drink) {
  const p = getCustomerProfile(profileId).preferences;
  const affinity = p.drinkAffinity[drink];
  if (!Object.hasOwn(p.drinkAffinity, drink)) return { allowed: false, affinity: null, reason: 'unknown_drink' };
  const restricted = affinity === 'restricted' || (p.hardRestrictions.alcoholFree && drink !== 'water');
  return { allowed: !restricted, affinity, reason: restricted ? 'hard_restriction' : 'preference' };
}
export function renderCustomerTemplate(template, values) {
  return template.replace(/\{(memory|clue|drink)\}/g, (_, key) => values[key] || '');
}
