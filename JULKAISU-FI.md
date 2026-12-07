# Tapio SaaS v2.0 RC – julkaisu Windowsilla, vaihe vaiheelta

Tämä on clean päivityspaketti nykyiseen `TapioRah/customer-iq`-repositorioon, ei koko tietokantaprojektin korvaaja. Säilytä GitHubin nykyiset migraatiot, dokumentit, historia ja muut tiedostot. Julkaisu ei edellytä uutta Supabase-migraatiota. Julkinen AI käyttää vain kuvitteellista dataa.

## 1. Pura paketti

Tallenna `Tapio-SaaS-v2.0-clean.zip` Lataukset-kansioon ja valitse Pura kaikki. Avaa sen sisältä `customer-iq-release` (tai kansio, jossa wrangler.jsonc näkyy). Älä siirrä vanhoja päivitysskriptejä mukaan. Tarkista tiedostot. `.gitignore` kuuluu pakettiin, `.wrangler`, .env, salaisuudet ja backup-kansiot eivät.

## 2. Varmista esikatselu ennen alkuperäisen korvaamista

Avaa sama musta komentokehote, jossa Node.js ja Wrangler toimivat. Kirjoita `cd /d `, vedä purettu projektikansio komentokehoteikkunaan ja paina Enter. Tarkista `dir`: wrangler.jsonc ja wrangler.preview.jsonc näkyvät. Jos Node ei löydy, suorita aiemmin puretusta Node-kansiosta nodevars.bat ensin. Älä käytä tuotannon julkaisukomentoa vielä.

```
node --version
node --test tests/*.mjs
npx wrangler deploy --config wrangler.preview.jsonc
```

Jos Node-testit eivät mene läpi, keskeytä. Jos Wrangler pyytää kirjautumista, käytä `npx wrangler login`. Tarkista, että julkaisun kohde on nimenomaan customer-iq-ai-preview. Tarkista laskutus ennen mallikutsuja; nopeusrajat eivät takaa kulukattoa.

Avaa https://customer-iq-ai-preview.rahkonentapio.workers.dev/ ja päivitä Ctrl+F5. Testaa AI Intelligence → Analyze → Use sample text → fictional confirmation → Analyze with AI → Ask AI → Action plan → Approve task → Backlog. Testaa myös muokkaus ja sivun päivitys.

**Kirjautuminen:** Valitse Sign in, käytä omaa aiemmin määritettyä demo-tiliä. Älä lähetä tunnuksia ChatGPT:hen/GitHubiin. Tarkista oikea workspace, Overview, Customers, Feedback, Revenue ja Sign out. Käytä vain demodataa. AI Intelligence ei kuulu kirjautuneen workspace-valikkoon. Tarkista mahdollisuuksien mukaan myös viewer- ja analyst-roolit. Mikäli kirjautuminen tai oikeudet eivät toimi, älä siirry tuotantoon. Katso release-gate kohdasta docs/product-owner/TEST-REPORT.md.

## 3. Varmista nykyisen Cloudflare-julkaisun palautus

Avaa https://dash.cloudflare.com/ → Workers & Pages → customer-iq → Deployments. Kirjaa viimeisin toimiva version ID tai ota itsellesi kuvakaappaus. Tarkista Settings/Builds: onko GitHub-repo kytketty ja mikä on production branch, root directory ja deploy command. Tarkista myös asetukset/bindingit ja mahdolliset custom domainit. Uusi wrangler.jsonc sisältää customer-iq:n, AI-, assets- ja rate-limit-bindingit; se voi muuttaa dashboardin asetuksia. Älä hyväksy odottamattomia poistomuutoksia. Jos et ole varma, lähetä asetusten kuva ilman salaisuuksia.

## 4. GitHub – päivitä olemassa oleva repo

1. Avaa https://github.com/TapioRah/customer-iq, kirjaudu GitHubiin.
2. Varmista, että olet repositorion juuressa. Add file → Upload files.
3. Avaa Resurssienhallinnassa customer-iq-release. Valitse sen **sisältö**, ei kansiota tai ZIPiä itseään. Vedä tiedostot ja kansiot GitHubin upload-alueelle (public, src, tests, docs, supabase, tools ja juuritiedostot). Varmista kansiopolut. Jos selain ei ota .gitignore-tiedostoa, lataa se erikseen.
4. Commit message: `Prepare v2.0 AI customer intelligence portfolio release`.
5. Valitse uusi branch ja pull request (esim. `release-v2.0`), älä vielä suoraan mainiin. Valitse Propose changes / Commit changes.
6. Avaa pull request. Files changed: tarkista, että vanhat SQL-migraatiot ja muut tiedostot jäävät ennalleen ja ettei salaisuuksia tai cachea näy. Älä poista vanhoja tiedostoja. Tarkista myös, ettei tuotantoon kytketty GitHub Build julkaise muita haaroja automaattisesti aktiiviseksi versioksi.
7. Kun preview, login, tietokannan release-tarkistukset ja Cloudflare-asetukset on hyväksytty, Merge pull request → Confirm merge. Jos GitHub Build julkaisee main-haaran, merge voi käynnistää tuotantojulkaisun; älä tee tätä ennen release-gatea.

## 5. Julkaise alkuperäiseen osoitteeseen

Jos Cloudflare on kytketty GitHubiin ja tuotanto julkaistaan automaattisesti, varmista että buildin root on repositorion juuri ja deploy command käyttää wrangler.jsonc:tä (esim. `npx wrangler deploy`). Tarkista onnistunut deployment. Älä tee toista manuaalista deployta tarpeettomasti.

Jos GitHub ei ole kytketty automaattiseen julkaisuun, suorita puhtaassa projektikansiossa vasta hyväksynnän jälkeen:

```
npx wrangler deploy --config wrangler.jsonc
```

Kohteen pitää olla customer-iq. Pidä preview erillisenä. Tarkista https://customer-iq.rahkonentapio.workers.dev/ ja toista testit myös kirjautuneessa tilassa. Previewssa tallennetut selaintiedot eivät siirry toiseen osoitteeseen; tämä on normaalia. Älä poista preview'ta ennen onnistunutta tarkastusta.

Jos jokin rikkoutuu, Cloudflare → customer-iq → Deployments → edellinen tunnetusti toimiva versio → Rollback. Jos GitHub-automaattijulkaisu on päällä, myös epäonnistunut muutos pitää perua tai korjata repossa, ettei se julkaistu uudelleen.

## 6. Viimeistele portfolio

Kun kaikki hyväksytty, päivitä README:n canonical-linkin tilamerkintä ja TEST-REPORT.md:n todelliset testitulokset. Luo GitHubissa Release/tag `v2.0` (vasta kun julkaisu on onnistunut), lisää kuvaus ja linkitä live-demo. Profiilin README:ssä linkki customer-iq-repositorioon ja alkuperäiseen URL:iin; valitse nykyinen dashboard-kuva docs/screenshots/08-dashboard-v13.png tai päivitetty release-kuva. Vanhojen kuvien lähteet on merkitty Product evolution -dokumenttiin. Älä väitä tuotantovalmiutta tai kaupallista kokemusta: portfolio on toimiva synteettisen datan AI SaaS -demo.

Viralliset ohjeet: https://docs.github.com/en/repositories/working-with-files/managing-files/adding-a-file-to-a-repository ; https://developers.cloudflare.com/workers/versions-and-deployments/rollbacks/ ; https://developers.cloudflare.com/workers/ci-cd/builds/ .
