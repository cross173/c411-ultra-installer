// Original tutorial panels; these are examples, never screenshots of a user account.
import AppKit
import Foundation

struct Panel {
    let file: String
    let title: String
    let lines: [(String, NSColor)]
    let footer: String
}
func color(_ hex: UInt32) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 255)/255, green: CGFloat((hex >> 8) & 255)/255, blue: CGFloat(hex & 255)/255, alpha: 1)
}
let ink = color(0xedf3ff), green = color(0x72e5b5), muted = color(0xacbdd3), orange = color(0xffd381)
let panels = [
 Panel(file:"01-reperer-la-session.png", title:"Repère visuel — sur quel ordinateur êtes-vous ?", lines:[
 ("SUR VOTRE ORDINATEUR",orange), ("Mac : prenom@Mac ~ %   |   Windows : PS C:\\Users\\prenom>",ink),
 ("ssh VOTRE_UTILISATEUR@VOTRE_SERVEUR",green),("",ink),("APRÈS CONNEXION : SUR ULTRA",orange),
 ("utilisateur@serveur:~$  ← les commandes suivantes vont ici",green)],
 footer:"Schéma pédagogique. Noms fictifs : ne recopiez pas le début de ligne."),
 Panel(file:"02-diagnostic.png",title:"Exemple illustré — diagnostic terminé",lines:[
 ("Application : 15059/TCP",ink),("Transport peer : 15059/UDP",ink),("Pairs BitTorrent : 40067/TCP",ink),
 ("Téléchargements : /home/utilisateur/downloads/c411",ink),
 ("Diagnostic terminé. Aucun téléchargement ni changement effectué.",green)],
 footer:"Exemple, pas une capture de votre compte. Les numéros réels seront ceux proposés chez vous."),
 Panel(file:"03-installation.png",title:"Exemple illustré — installation réussie",lines:[
 ("C411 installé ; service utilisateur actif et activé.",green),("",ink),
 ("Appairage : copie la ligne c411:// dans ton application,",ink),("sans la partager.",ink),
 ("c411://[CODE PRIVÉ À COPIER DANS C411]",orange)],
 footer:"Exemple illustré. Aucun vrai code ni QR code n’est reproduit."),
 Panel(file:"04-service.png",title:"Exemple illustré — les deux résultats attendus",lines:[
 ("systemctl --user status c411-seedbox --no-pager",muted),("Active: active (running)",green),("",ink),
 ("systemctl --user is-enabled c411-seedbox",muted),("enabled",green)],
 footer:"Exemple illustré. Le PID, la date et la mémoire varient selon le serveur."),
 Panel(file:"05-ports-stricts.png",title:"Schéma — comment les ports sont contrôlés",lines:[
 ("1. ATTRIBUTION ULTRA",orange),("Lister les numéros autorisés : app-ports free",ink),
 ("2. DISPONIBILITÉ RÉELLE",orange),("Écarter les numéros déjà occupés : ss",ink),
 ("3. DÉMARRAGE STRICT",orange),("Ports explicites ; pas de repli aléatoire silencieux",ink),
 ("4. VÉRIFICATION APRÈS DÉMARRAGE",orange),("Rapport natif live + sockets du processus",green)],
 footer:"Deux numéros : API TCP + peer UDP sur le premier ; BitTorrent TCP sur le second.")
]
let destination = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "docs/images")
try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: true)
func drawText(_ text: String, x: CGFloat, y: CGFloat, font: NSFont, foreground: NSColor) {
 (text as NSString).draw(at: NSPoint(x:x,y:y), withAttributes:[.font:font,.foregroundColor:foreground])
}
for panel in panels {
 let width=1100, height=150+panel.lines.count*36
 guard let bitmap=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:width,pixelsHigh:height,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0), let context=NSGraphicsContext(bitmapImageRep:bitmap) else { fatalError("Bitmap unavailable") }
 NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current=context
 color(0x101b2c).setFill(); NSBezierPath(rect:NSRect(x:0,y:0,width:width,height:height)).fill()
 color(0x22334d).setFill(); NSBezierPath(rect:NSRect(x:0,y:height-56,width:width,height:56)).fill()
 drawText(panel.title,x:28,y:CGFloat(height-38),font:.systemFont(ofSize:20,weight:.semibold),foreground:ink)
 for (i,line) in panel.lines.enumerated() {
  drawText(line.0,x:30,y:CGFloat(height-106-i*36),font:.monospacedSystemFont(ofSize:19,weight:.regular),foreground:line.1)
 }
 drawText(panel.footer,x:30,y:20,font:.systemFont(ofSize:15),foreground:muted)
 NSGraphicsContext.restoreGraphicsState()
 guard let data=bitmap.representation(using:.png,properties:[:]) else { fatalError("PNG unavailable") }
 try data.write(to:destination.appendingPathComponent(panel.file))
 print(panel.file)
}
