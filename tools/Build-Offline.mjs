import {readFileSync,writeFileSync,mkdirSync} from 'node:fs';
const root = new URL('../',import.meta.url);
const read = name => readFileSync(new URL(name,root),'utf8');
const art = name => 'data:image/png;base64,'+readFileSync(new URL('assets/Lumen-'+name+'.png',root)).toString('base64');
const css = read('offline/style.css').replace('../assets/Lumen-Aurora.png',()=>art('Aurora'));
const js = read('offline/game.js');
const html = read('offline/index.html')
  .replace('<link rel="stylesheet" href="style.css">',()=>'<style>'+css+'</style>')
  .replace('../assets/Lumen-Orrery.png',()=>art('Orrery'))
  .replace('<script src="game.js"></script>',()=>'<script>'+js+'</script>');
mkdirSync(new URL('out/',root),{recursive:true});
writeFileSync(new URL('Lumen-Play.html',root),html);
