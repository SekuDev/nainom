import { chromium } from 'playwright';
import assert from 'node:assert/strict';
const browser=await chromium.launch({headless:true});
try {
 for(const width of [320,390,768,1280]){
  const context=await browser.newContext({viewport:{width,height:844},reducedMotion:'reduce'});
  const page=await context.newPage();const errors=[];page.on('pageerror',e=>errors.push(e.message));
  await page.goto('http://127.0.0.1:8080/');await page.locator('#today').waitFor();
  assert.equal(await page.title(),'Nainom');
  assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),'horizontal overflow '+width);
  const nav=width<=850?'#dock':'#side';
  await page.locator(nav+' [data-nav=settings]').click();await page.locator('#settings').waitFor();
  await page.locator('[data-do=seed]').click();await page.locator(nav+' [data-nav=today]').click();await page.locator('#today').waitFor();
  assert.ok(Number(await page.locator('#total').textContent())>=2);
  await page.locator('#timeline [data-do=take]').first().click();assert.equal(await page.locator('#taken').textContent(),'1');
  await page.locator('[data-filter=taken]').click();assert.equal(await page.locator('#timeline .dose').count(),1);
  await page.locator('#timeline [data-do=take]').click();assert.equal(await page.locator('#taken').textContent(),'0');
  await page.locator('[data-filter=all]').click();
  await page.locator(nav+' [data-nav=cabinet]').click();await page.locator('#cabinet').waitFor();
  await page.locator('#cabinet [data-do=add]').click();await page.locator('#medForm [name=name]').fill('Browser test sample');await page.locator('#medForm [name=dose]').fill('1 fictional unit');await page.locator('#medForm button[type=submit], #medForm button.primary').click();
  await page.locator('#search').fill('Browser test');assert.equal(await page.locator('#cabinetList article').count(),1);
  await page.reload();await page.locator('#cabinet').waitFor();await page.locator('#search').fill('Browser test');assert.equal(await page.locator('#cabinetList article').count(),1);
  assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),'cabinet overflow '+width);
  assert.deepEqual(errors,[]);await context.close();
 }
 console.log('Browser flows passed at four viewport widths.');
} finally {await browser.close()}
