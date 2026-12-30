from pathlib import Path
import tempfile,subprocess,shutil
root=Path(__file__).resolve().parent
failed=[]
cases=[
('duplicate','[@a; @b]','@article{a,title={One},doi={10.1000/a}}\n@article{b,title={Two},url={https://doi.org/10.1000/A}}','2 flagged','Same DOI under a, b.'),
('mismatch','[@a]','@article{a,title={One},doi={10.1000/a},url={https://doi.org/10.1000/b}}','1 flagged','Link points'),
('versions','[@a; @b]','@article{a,title={One},doi={10.1000/a}}\n@article{b,title={One},doi={10.1000/b}}','2 flagged','different DOIs'),
('unknown','[@missing]','@article{a,title={One}}','0 references','<code>missing</code>'),
('repeated','[@a]\n\n[@a]','@article{a,title={One}}','1 reference found · 0 flagged','2 citations'),
('empty','None','@article{a,title={One}}','0 references found','skipped'),
('nocite','[@a]','@article{a,title={One}}\n@article{b,title={Two}}','1 reference found','One'),
('format','[@a]','@article{a,title={One},doi={not-a-doi}}','1 flagged','DOI format'),
('unicode','[@a]','@article{a,title={研究é},note={EXCLUDE},keywords={EXCLUDE}}','0 flagged','研究é'),
('escape','[@a]','@article{a,title={A <script> an example},author={Someone, A.}}','1 reference found','&lt;script&gt;'),
]
for name,cite,src,found,also in cases:
 with tempfile.TemporaryDirectory() as d:
  folder=Path(d)
  shutil.copytree(root/'_extensions',folder/'_extensions')
  (folder/'library.bib').write_text(src)
  (folder/'test.qmd').write_text('---\nbibliography: library.bib\nnocite: |\n  @*\n---\n\n'+cite+'\n')
  pr=subprocess.run(['quarto','render','test.qmd','--to','citeaudit-html','--no-execute','--quiet'],cwd=folder,capture_output=True)
  if pr.returncode!=0: failed.append(name); print('failed',name,pr.stderr[-210:]); continue
  text=(folder/'test.citeaudit.html').read_text()
  if found not in text or also not in text or 'EXCLUDE' in text or text.count('<script>')!=1:
   failed.append(name); print('failed',name,text.split('id="list">')[-1][:480])
  else: print(name,'passed')

if failed: raise SystemExit('Failures: ' + ', '.join(failed))
