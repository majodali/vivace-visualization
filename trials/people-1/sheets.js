// Makes sheets.pdf from the descriptions beside it, drawn by the tool as it is.
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const { execFileSync } = require('child_process');
const here = __dirname, vis = path.join(here, '../../_build/default/bin/main.exe');
const run = (...a) => execFileSync(vis, a, { encoding: 'utf8' });
const file = f => path.join(here, 'files', f);
const esc = s => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');
const text = f => '<pre>' + esc(fs.readFileSync(file(f), 'utf8').trim()) + '</pre>';
const picture = (f, name) => {
  run('check', file(f)); // stops here unless it is sound
  return '<div class="pic">' + run('draw', file(f), name) + '</div>';
};
const table = rows => '<table>' + rows.map((r, i) =>
  '<tr>' + r.map(c => i ? `<td>${c}</td>` : `<th>${c}</th>`).join('') + '</tr>').join('') + '</table>';
const lines = n => '<div class="line"></div>'.repeat(n);
const ask = qs => '<ol>' + qs.map(q => `<li>${q}${lines(2)}</li>`).join('') + '</ol>';

const loans = table([['', 'March', 'April', 'May', 'June'], ['books', 60, 58, 55, 57],
  ['film', 34, 32, 27, 22], ['audio', 15, 24, 31, 38]]);
const desk = table([['task', 'minutes'], ['Lending', 20], ['Returns', 14], ['Finding things', 14],
  ['Phone calls', 7], ['Tidying', 5]]);
const chartWords = `<p>This is a line chart of the loans a library made each month, by kind.
  The point it makes is that audio passes film in May.</p>${loans}
  <p>There is a line for each kind, with a point for each month. The months run across, in order, and
  the number of loans goes up the side, starting from 0. Each kind has its own colour, and its name is
  written at the last point of its line. The line for audio stands out strongly, and the other lines are
  quiet.</p>`;
const ringWords = `<p>This picture shows how an hour at a library desk is spent. The point it makes is
  that lending takes a third of the minutes.</p>${desk}
  <p>There is a ring like a clock face, with a tick for each minute of each task. The ticks follow the
  order of the table, clockwise from the top, and each task has its own colour. Outside the ring, beside
  the ticks of each task, a note gives the task and its minutes, followed by "min". In the centre of the
  ring it says how many of all the minutes are lending, in the form "N of N minutes are lending", with
  both numbers taken from the table. The ticks and the note for lending stand out strongly.</p>`;
const read = 'Sketch what a viewer of this picture would see.';

const sheets = [
  ['A description', read, text('loans.vis')],
  ['A description', read, chartWords],
  ['A description', read, text('desk-hour.vis')],
  ['A description', read, ringWords],
  ['Questions on the loans', 'You can look back at the description.', ask([
    'How does a viewer know which line is film?',
    'Which line is meant to stand out?',
    'Where does the scale for loans start?',
    'Suppose audio had 50 loans in June. What would change in the picture?',
    'Write down all the words and numbers a viewer would see.'])],
  ['Questions on the hour', 'You can look back at the description.', ask([
    'How does a viewer know what a colour stands for?',
    'Which task is meant to stand out?',
    'Read the ring as a clock. At which minutes do the ticks for Returns begin and end?',
    'Suppose Lending took 25 minutes. What would the centre say?',
    'Write down all the words and numbers a viewer would see.'])],
  ['The loans, with their picture', 'Keep this sheet.', text('loans.vis') + picture('loans.vis', 'Loans by month')],
  ['The hour, with its picture', 'Keep this sheet.', text('desk-hour.vis') + picture('desk-hour.vis', 'An hour at the desk')],
  ['Find the differences', 'The picture should match the description. Mark every place where it does not.',
    text('branches.vis') + picture('key/branches-as-drawn.vis', 'Loans by branch, as drawn')],
  ['Four changes', 'The description from the last sheet is open on the computer. Change it so that:', `<ol class="wide">
    <li>there is a fourth branch, Harbour, with 120 loans;</li>
    <li>the words beside each bar give the number first, and then the branch;</li>
    <li>under the title there is another line: Main lends the most;</li>
    <li>all the bars have the same colour.</li></ol>`],
  ['Write a description', 'Write a description that would give this picture. Here are the numbers.',
    table([['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'], ['adults', 80, 74, 69, 77, 90], ['children', 20, 28, 64, 31, 45]])
    + picture('key/visits.vis', 'Visits in a week')],
  ['Two ways to say it', 'A description can state the point of a picture. Here are two ways, for the hour at the desk.',
    `<p class="say">A. a third of the hour goes on lending</p><p class="say">B. Lending is a third of the minutes</p>
    <ol><li>Do they say the same thing? If not, what is different?${lines(2)}</li>
    <li>Which would you rather write?${lines(1)}</li>
    <li>A program can check that B is true, and says so if the numbers change. It cannot check A. Does that change
    your answer? Why?${lines(3)}</li></ol>`],
];

const html = `<style>
  @page { size: A4; margin: 0 } body { margin: 0; font: 13pt/1.45 Helvetica, Arial, sans-serif; color: #111 }
  section { box-sizing: border-box; width: 210mm; height: 296mm; padding: 16mm 14mm; page-break-after: always; position: relative; overflow: hidden }
  section:last-child { page-break-after: auto } h1 { font-size: 18pt; margin: 0 0 2mm } .do { margin: 0 0 6mm }
  pre { font: 9.6pt/1.45 "DejaVu Sans Mono", Menlo, Consolas, monospace; margin: 0 0 5mm; white-space: pre }
  table { border-collapse: collapse; margin: 3mm 0 5mm } th, td { padding: 1mm 5mm 1mm 0; text-align: left }
  th { border-bottom: 1px solid #888 } .pic svg { display: block; max-width: 100%; height: auto; max-height: 95mm }
  .line { border-bottom: 1px solid #aaa; height: 9mm } li { margin-bottom: 6mm } .say { font-size: 15pt; margin: 4mm 0 }
  footer { position: absolute; bottom: 9mm; left: 14mm; right: 14mm; font-size: 9pt; color: #555; display: flex; justify-content: space-between }
</style>` + sheets.map(([h, d, b], i) =>
  `<section><h1>${h}</h1><p class="do">${d}</p>${b}<footer><span>Sheet ${i + 1}</span><span>Participant P___</span></footer></section>`).join('');

(async () => {
  const browser = await chromium.launch(), page = await browser.newPage();
  await page.setContent(html);
  const cut = await page.evaluate(() => [...document.querySelectorAll('section')]
    .map((s, i) => [i + 1, s.scrollHeight > s.clientHeight || s.querySelector('footer').getBoundingClientRect().top
      < Math.max(...[...s.children].filter(c => c.tagName !== 'FOOTER').map(c => c.getBoundingClientRect().bottom))])
    .filter(x => x[1]).map(x => x[0]));
  if (cut.length) throw new Error('Too long for a page: sheet ' + cut.join(', '));
  // Indentation means something in a description, so no line of one may wrap.
  const wide = await page.evaluate(() => [...document.querySelectorAll('pre')].filter(p => p.scrollWidth > p.clientWidth).length);
  if (wide) throw new Error('A line of a description is too long for its sheet.');
  await page.pdf({ path: path.join(here, 'sheets.pdf'), preferCSSPageSize: true, printBackground: true });
  await browser.close();
})().catch(e => { console.error(e.message); process.exit(1) });
