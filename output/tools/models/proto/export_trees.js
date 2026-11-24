// Writes the trees exactly as the prototype draws them (2026-11-24): run in the console of camp3d_game.html (camp3d-test,
// http://localhost:8766/camp3d_game.html, with the artifact's ai3d_test/tripo/tree_round.glb, tree_pine.glb, tree_cherry.glb
// beside it) once R3.ready, while a receiver listens on http://localhost:8768/?n=<name> and saves each POST as <name>.txt.
// tree_round / tree_pine: the lighter mesh the land and the forest use (the prototype's lite() of the colour-baked model);
// tree_cherry: makeSakura()'s tree. Lines: "V x y z nx ny nz r g b" (model space, 1 tall, sRGB 0-255), "F a b c" (0-based).
// bake_scene.ps1 (Proto) turns them into the game's HF3D_tree_round_lite, HF3D_tree_pine_lite and HF3D_tree_cherry.
const THREE = R3.THREE;
const { SimplifyModifier } = await import('three/addons/modifiers/SimplifyModifier.js');
const { mergeVertices } = await import('three/addons/utils/BufferGeometryUtils.js');
// the prototype's lite(), word for word
function lite(geo) { if (geo.userData.noLite) return geo; let out = geo;
  try { const g = mergeVertices(geo.clone().deleteAttribute('normal')); out = new SimplifyModifier().modify(g, Math.floor(g.attributes.position.count * .82)); out.computeVertexNormals();
    const n = out.attributes.normal; for (let i = 0; i < n.count; i++) if (Math.hypot(n.getX(i), n.getY(i), n.getZ(i)) < 1e-6) n.setXYZ(i, 0, 1, 0) } catch (e) { out = geo } return out }
for (const id of ['tree_round', 'tree_pine', 'tree_cherry']) {
  const M = R3.models[id]; M.scene.updateMatrixWorld(true); const lines = []; let base = 0;
  M.scene.traverse(o => { if (!o.isMesh) return;
    const geo = lite(o.geometry), p = geo.attributes.position, n = geo.attributes.normal, c = geo.attributes.color, mw = o.matrixWorld, nm = new THREE.Matrix3().getNormalMatrix(mw), v = new THREE.Vector3(), w = new THREE.Vector3(), col = new THREE.Color();
    for (let i = 0; i < p.count; i++) { v.fromBufferAttribute(p, i).applyMatrix4(mw); w.fromBufferAttribute(n, i).applyMatrix3(nm).normalize();
      col.setRGB(c.getX(i), c.getY(i), c.getZ(i)); const h = col.getHex(THREE.SRGBColorSpace);
      lines.push('V ' + v.x.toFixed(5) + ' ' + v.y.toFixed(5) + ' ' + v.z.toFixed(5) + ' ' + w.x.toFixed(4) + ' ' + w.y.toFixed(4) + ' ' + w.z.toFixed(4) + ' ' + (h >> 16 & 255) + ' ' + (h >> 8 & 255) + ' ' + (h & 255)) }
    const ix = geo.index, nt = ix ? ix.count / 3 : p.count / 3;
    for (let t = 0; t < nt; t++) { const a = ix ? ix.getX(t * 3) : t * 3, b = ix ? ix.getX(t * 3 + 1) : t * 3 + 1, d = ix ? ix.getX(t * 3 + 2) : t * 3 + 2; lines.push('F ' + (base + a) + ' ' + (base + b) + ' ' + (base + d)) }
    base += p.count });
  await fetch('http://localhost:8768/?n=' + id, { method: 'POST', body: lines.join('\n') }) }
