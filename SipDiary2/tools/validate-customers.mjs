import { readdir, readFile } from 'node:fs/promises';
import { isDeepStrictEqual } from 'node:util';
import { CUSTOMER_PROFILES, createCustomerCatalog } from '../src/customer-profiles.js';

const directory = new URL('../src/data/customers/', import.meta.url);
const names = (await readdir(directory)).filter(name => name.endsWith('.json') && name !== 'profile.schema.json');
const profiles = [];
for (const name of names) {
  const profile = JSON.parse(await readFile(new URL(name, directory), 'utf8'));
  if (name !== `${profile.id}.json`) throw new Error(`${name}: filename must match profile ID`);
  profiles.push(profile);
}
const catalog = createCustomerCatalog(profiles);
if (!isDeepStrictEqual(catalog, CUSTOMER_PROFILES)) throw new Error('Profile files and runtime registry differ; register all profiles in src/customer-profiles.js');
console.log(`Validated ${profiles.length} customer profiles: ${profiles.map(p => p.id).join(', ')}`);
