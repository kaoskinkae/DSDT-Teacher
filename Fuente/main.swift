import WebKit
import Sparkle
import AppKit
import UniformTypeIdentifiers
let app = NSApplication.shared
app.setActivationPolicy(.regular)
app.appearance = NSAppearance(named:.darkAqua)
let bg = NSColor(red:0.145,green:0.155,blue:0.195,alpha:1)
let font = NSFont.monospacedSystemFont(ofSize:11,weight:.regular)
class Editor:NSTextView {
 var starts=[0]
 func indexLines(){
    starts=[0]
    for (i,c) in string.utf16.enumerated() where c==10 {starts.append(i+1)}
    needsDisplay=true
 }
 override func didChangeText(){super.didChangeText(); indexLines()}
 override func drawBackground(in dirtyRect:NSRect){
    super.drawBackground(in:dirtyRect)
    guard let lm=layoutManager,let tc=textContainer else{return}
    let rect=visibleRect
    NSColor(white:0.11,alpha:1).setFill()
    NSRect(x:rect.minX,y:rect.minY,width:57,height:rect.height).fill()
    var i=lm.glyphRange(forBoundingRect:rect.offsetBy(dx:-62,dy:-8),in:tc).location
    while i<lm.numberOfGlyphs {
        var range=NSRange()
        let box=lm.lineFragmentRect(forGlyphAt:i,effectiveRange:&range)
        if box.minY>rect.maxY {break}
        let n=lm.characterIndexForGlyph(at:i)
        var a=0,b=starts.count
        while a<b {let m=(a+b)/2;if starts[m]<=n {a=m+1}else{b=m}}
        if a>0 && starts[a-1]==n {
            (String(format:"%6d",a) as NSString).draw(at:NSPoint(x:rect.minX+4,y:box.minY+8),withAttributes:[.font:fontForNumbers,.foregroundColor:NSColor.lightGray])
        }
        if NSMaxRange(range)<=i {break};i=NSMaxRange(range)
    }
 }
}
let fontForNumbers=NSFont.monospacedSystemFont(ofSize:10,weight:.regular)
func label(_ str:String)->NSTextField{
 let l=NSTextField(labelWithString:str);l.font = .systemFont(ofSize:11,weight:.medium);l.lineBreakMode = .byTruncatingMiddle;return l
}
final class OctopusButton:NSImageView {
 var hits=[TimeInterval]()
 var show:(()->Void)?
 override func mouseDown(with event:NSEvent){tap(event.timestamp)}
 func tap(_ time:TimeInterval){
    hits=hits.filter{time-$0<3};hits.append(time)
    if hits.count==5 {hits.removeAll();show?()}
 }
}
class Teacher:NSObject,NSWindowDelegate,NSTextViewDelegate {
 let win=NSWindow(contentRect:NSRect(x:0,y:0,width:1160,height:720),styleMask:[.titled,.resizable,.closable,.miniaturizable],backing:.buffered,defer:false)
 let editors=[Editor(),Editor()],titles=[label("Original · Solo lectura"),label("Modificación · Editable")]
 let status=label("Abre un archivo .dsl para empezar")
 var paths=[URL](),dirty=false
 func button(_ name:String,_ sel:Selector)->NSButton{NSButton(title:name,target:self,action:sel)}
  lazy var teach=button("Analizar",#selector(analyze))
 let note=label("Profesor · Abre un DSDT y pulsa Analizar.")
 var trial:NSRange?
 var speed=NSPopUpButton()
 var playing=false
 var timer:Timer?
 lazy var acceptButton=button("Aceptar cambio",#selector(acceptChange))
 lazy var cancelButton=button("Descartar",#selector(cancelChange))
 var proposal="Return (GPLD (One, 0x04))"
 var pending:NSRange?
 var before:NSAttributedString?
 var changed:NSRange { NSRange(location:pending!.location,length:proposal.utf16.count) }
 func highlight(_ i:Int,_ range:NSRange){
    let view=editors[i]
    view.layoutManager?.addTemporaryAttribute(.backgroundColor,value:i==0 ? NSColor.systemRed.withAlphaComponent(0.35):NSColor.systemGreen.withAlphaComponent(0.35),forCharacterRange:range)
    view.setSelectedRange(NSRange(location:range.location,length:0))
    view.centerSelectionInVisibleArea(nil)
    view.scrollRangeToVisible(range)
 }
 func clearMarks(){
    for v in editors {v.layoutManager?.removeTemporaryAttribute(.backgroundColor,forCharacterRange:NSRange(location:0,length:v.string.utf16.count))}
 }
 func finishReview(){
    clearMarks();pending=nil;before=nil;acceptButton.isHidden=true;cancelButton.isHidden=true
    editors[1].isEditable=true
    header.arrangedSubviews.compactMap{$0 as? NSButton}.forEach{$0.isEnabled=true}
    resetLesson();update()
 }
 @objc func acceptChange(){
    guard !busy,let r=pending,let old=before else{return}
    let left=editors[0],right=editors[1]
    guard NSMaxRange(r)<=left.string.utf16.count,(left.string as NSString).substring(with:r)==old.string else{
        note.stringValue="Las líneas originales ya no coinciden. Descarta la prueba y revisa las ediciones manuales.";return
    }
    clearMarks()
    left.textStorage?.replaceCharacters(in:r,with:right.textStorage!.attributedSubstring(from:changed))
    left.indexLines();dirty=true;win.isDocumentEdited=true
    titles[0].stringValue="Original actualizado · En memoria"
    finishReview()
    compileLesson(false)
 }
 @objc func cancelChange(){
    guard !busy,pending != nil,let old=before else{return}
    clearMarks();editors[1].textStorage?.replaceCharacters(in:changed,with:old);editors[1].indexLines()
    finishReview();note.stringValue="Prueba descartada. Puedes volver a pulsar Analizar."
 }

 var busy=false
 var header=NSStackView()
 var kept=Set<String>()
 var currentKey:String?
 lazy var keepButton=button("Conservar en azul",#selector(toggleKeep))
 @objc func toggleKeep(){
    guard let k=currentKey,!busy,pending==nil else{return}
    if kept.contains(k){kept.remove(k)}else{kept.insert(k)}
    compileLesson(false)
 }
 func resetLesson(){mode.isEnabled=true;findings.isEnabled=true;audit=[];findings.removeAllItems();clearMarks();keepButton.isHidden=true;currentKey=nil;note.textColor = .systemTeal;why.isEnabled=false;bubble.close();trial=nil;teach.title="Analizar";note.stringValue="Profesor · Pulsa Analizar para compilar la copia."}
 @objc func analyze(){
    let e=editors[1]
    if busy {playing.toggle();teach.title=playing ? "Pausa":"Continuar";return}
    bubble.close()
    if let previous=pending,let old=before {
        clearMarks();e.textStorage?.replaceCharacters(in:changed,with:old);e.indexLines();trial=previous
    }
    if let r=trial {
        guard NSMaxRange(r)<=editors[0].string.utf16.count,(editors[0].string as NSString).substring(with:r)==(e.string as NSString).substring(with:r) else{note.stringValue="El bloque original no coincide con la copia. Revisa las ediciones manuales.";return}
        mode.isEnabled=false;findings.isEnabled=false;pending=r;before=e.textStorage!.attributedSubstring(from:r)
        clearMarks();note.textColor = .systemTeal;highlight(0,r);highlight(1,r)
        acceptButton.isHidden=true;cancelButton.isHidden=true
        trial=nil;busy=true;playing=true;teach.title="Pausa";header.arrangedSubviews.compactMap{$0 as? NSButton}.filter{$0 !== teach}.forEach{$0.isEnabled=false}
        e.isEditable=false
        let chars=Array(proposal)
        var k=0,ticks = -18
        note.stringValue=reason
        timer=Timer.scheduledTimer(withTimeInterval:0.035,repeats:true){[self] t in
            guard playing else{return}
            ticks+=1;if ticks < [40,16,8,4,2,1][speed.indexOfSelectedItem]{return};ticks=0
            if k==0 {e.layoutManager?.removeTemporaryAttribute(.backgroundColor,forCharacterRange:r)}
            e.textStorage?.replaceCharacters(in:k==0 ? r:NSRange(location:r.location+k,length:0),with:String(chars[k]))
            k+=1;e.setSelectedRange(NSRange(location:r.location+k,length:0));e.needsDisplay=true
            if k==chars.count{
                t.invalidate();e.isEditable=false;busy=false;e.indexLines();e.undoManager?.removeAllActions()
                highlight(1,changed)
                acceptButton.isHidden=false;cancelButton.isHidden=false
                acceptButton.isEnabled=true;cancelButton.isEnabled=true
                teach.title="Repetir";update();compileLesson(true)
            }
        }
        return
    }
    compileLesson(false)
 }
 let mode=NSPopUpButton(), findings=NSPopUpButton()
 var audit:[(Int,String,String)]=[]
 func addFinding(_ line:Int,_ name:String,_ info:String){
    audit.append((line,name,info))
    findings.addItem(withTitle:"\(audit.count) · L\(line) · \(name)")
 }
 @objc func selectFinding(){
    guard pending==nil,!busy,audit.indices.contains(findings.indexOfSelectedItem) else{return}
    let (line,name,info)=audit[findings.indexOfSelectedItem]
    if findings.indexOfSelectedItem==0 {compileLesson(false);return}
    clearMarks();trial=nil;why.isEnabled=false;keepButton.isHidden=true;teach.title="Analizar"
    note.stringValue="\(name) · \(info)"
    note.textColor=name.hasPrefix("🔴") ? .systemRed : name.hasPrefix("🟡") ? .systemYellow : .systemTeal
    let e=editors[1]
    guard line>0,line<=e.starts.count else{return}
    let r=(e.string as NSString).lineRange(for:NSRange(location:e.starts[line-1],length:0))
    e.layoutManager?.addTemporaryAttribute(.backgroundColor,value:note.textColor!.withAlphaComponent(0.26),forCharacterRange:r)
    e.setSelectedRange(NSRange(location:r.location,length:0));e.centerSelectionInVisibleArea(nil)
 }
 func scanSSDT(_ text:String){
    let cleaned=text.replacingOccurrences(of:#"(?s)/\*.*?\*/|//[^\n]*|"[^"\n]*""#,with:"",options:.regularExpression)
    let external=try! NSRegularExpression(pattern:#"(?m)^\s*External\s*\(\s*([^,\s)]+)"#,options:.caseInsensitive)
    let n=cleaned as NSString
    var names=Set<String>()
    for m in external.matches(in:cleaned,range:NSRange(location:0,length:n.length)){
        let path=n.substring(with:m.range(at:1))
        names.insert(path.uppercased())
    }
    let raw=text as NSString
    let regex=try! NSRegularExpression(pattern:#"(?s)/\*.*?\*/|//[^\n]*|"[^"\n]*"|\b(Scope|External|Method|OperationRegion|Device)\s*\(\s*([^,\s)]+)"#,options:.caseInsensitive)
    var seen=Set<String>(),line=1
    for m in regex.matches(in:text,range:NSRange(location:0,length:raw.length)){
        guard m.range(at:1).location != NSNotFound else{continue}
        while line<editors[1].starts.count && editors[1].starts[line]<=m.range.location{line+=1}
        let kind=raw.substring(with:m.range(at:1)).uppercased(),path=raw.substring(with:m.range(at:2)).uppercased()
        switch kind {
        case "EXTERNAL":
            if !seen.insert(path).inserted {addFinding(line,"External · "+path,"Nombre repetido. Compara los ámbitos y los tipos antes de unificar declaraciones.")}
            else {addFinding(line,"External · "+path,"Comprueba que el objeto existe y que su tipo coincide con el de la tabla que lo define.")}
        case "SCOPE": addFinding(line,"Scope · "+path,names.contains(path) ? "Hay un External con esa ruta. Verifica que el destino real del equipo coincide." : "Sin External con el mismo texto. Comprueba el ámbito relativo y si el destino está definido localmente o en otra tabla.")
        case "OPERATIONREGION":addFinding(line,"Región · "+path,"Contrasta dirección y longitud con el firmware antes de evaluar posibles solapamientos.")
        case "DEVICE":addFinding(line,"Device · "+path,"Comprueba que no exista ya otro dispositivo con esa ruta completa en el equipo.")
        default:if path=="_STA" {addFinding(line,"Método _STA","Revisa qué dispositivos quedan visibles en cada rama y cómo cambia el resultado según el sistema.")}
        }
    }
 }
 @objc func changeMode(){
    guard pending==nil else{return}
    resetLesson()
    if !paths.isEmpty {compileLesson(false)}
 }
 func compileLesson(_ result:Bool){
    let e=editors[1]
    guard !paths.isEmpty else{note.stringValue="Abre primero un archivo DSL o ASL.";return}
    do {
        let ssdt=mode.indexOfSelectedItem==1
        if !result {resetLesson()}
        if e.string.range(of:#"(?i)\bInclude\s*\(|#\s*include"#,options:.regularExpression) != nil {note.stringValue="Se requiere una tabla autónoma sin Include.";return}
        let signature=ssdt ? "SSDT":"DSDT"
        guard e.string.range(of:"(?i)DefinitionBlock\\s*\\(\\s*\"[^\"]*\"\\s*,\\s*\""+signature+"\"",options:.regularExpression) != nil else{note.stringValue="La cabecera no corresponde al modo "+signature+". Selecciona la tabla correcta.";return}
        let dir=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at:dir,withIntermediateDirectories:true)
        defer{try? FileManager.default.removeItem(at:dir)}
        let source=dir.appendingPathComponent("teacher.dsl")
        try e.string.write(to:source,atomically:true,encoding:.utf8)
        let proc=Process(),pipe=Pipe()
        proc.executableURL=URL(fileURLWithPath:"/Applications/MaciASL.app/Contents/MacOS/iasl-stable")
        proc.currentDirectoryURL=dir;proc.arguments=["-p","teacher","teacher.dsl"];proc.standardError=pipe;proc.standardOutput=pipe
        try proc.run();let log=String(decoding:pipe.fileHandleForReading.readDataToEndOfFile(),as:UTF8.self);proc.waitUntilExit()
        let rx=try NSRegularExpression(pattern:#"teacher\.dsl[ \t]+(\d+):[^\n]*\n[ \t]*(Error|Warning)[ \t]+(\d+)[ \t]*-[ \t]*([^\n]*)"#)
        let ns=log as NSString
        let hits=rx.matches(in:log,range:NSRange(location:0,length:ns.length))
        func field(_ h:NSTextCheckingResult,_ n:Int)->String{ns.substring(with:h.range(at:n))}
        let errors=hits.filter{field($0,2)=="Error"}
        let warnings=hits.filter{field($0,2)=="Warning"}
        func key(_ h:NSTextCheckingResult)->String{
            let n=Int(field(h,1)) ?? 0
            guard n>0,n<=e.starts.count else{return field(h,0)}
            let str=e.string as NSString
            return field(h,1)+"|"+field(h,3)+"|"+field(h,4)+"|"+str.substring(with:str.lineRange(for:NSRange(location:e.starts[n-1],length:0)))
        }
        let yellow=warnings.filter{!kept.contains(key($0))}
        let blue=warnings.count-yellow.count
        if result{
            note.stringValue="Prueba · \(errors.count) errores y \(warnings.count) advertencias. Verifica la definición externa. Repite, acepta o descarta."
            return
        }
        clearMarks();keepButton.isHidden=true;currentKey=nil
        note.textColor = .systemTeal
        guard proc.terminationStatus==0 || !errors.isEmpty else{note.stringValue="La compilación falló. No se puede pasar a las advertencias.";return}
        if errors.isEmpty {kept.formIntersection(Set(warnings.map(key)))}
        for h in (errors.isEmpty ? warnings : errors){
            let code=field(h,3),desc=field(h,4).replacingOccurrences(of:"^",with:"")
            let advice=["3115":"Identifica qué ruta acaba sin devolver valor. Comprueba qué espera quien invoca el método.","6126":"Revisa paréntesis, argumentos y cierres en la línea anterior. Corrige el primer fallo y recompila.","6084":"Comprueba la ruta y las dependencias externas antes de crear un objeto."][code] ?? "Revisa la declaración y sus referencias. Edita la copia y vuelve a analizar."
            addFinding(Int(field(h,1)) ?? 1,(errors.isEmpty ? (kept.contains(key(h)) ? "🔵 ":"🟡 "):"🔴 ")+code,desc+" · "+advice)
        }
        if ssdt && errors.isEmpty {scanSSDT(e.string)}
        let red = !errors.isEmpty
        if !red {
            for h in warnings where kept.contains(key(h)){
                guard let n=Int(field(h,1)),n>0,n<=e.starts.count else{continue}
                let range=(e.string as NSString).lineRange(for:NSRange(location:e.starts[n-1],length:0))
                e.layoutManager?.addTemporaryAttribute(.backgroundColor,value:NSColor.systemBlue.withAlphaComponent(0.28),forCharacterRange:range)
            }
        }
        let retained = !red && yellow.isEmpty && blue>0
        guard let hit=errors.first ?? yellow.first ?? warnings.first,let line=Int(field(hit,1)),line>0 else{
            teach.title="Compilar"
            note.stringValue=audit.isEmpty ? "Sin diagnósticos de línea detectados." : "Compilación limpia. Revisa las sugerencias del menú. Son comprobaciones manuales.";findings.selectItem(at:-1);return
        }
        findings.selectItem(at:(red ? errors:warnings).firstIndex(of:hit) ?? 0);let code=field(hit,3)
        let color:NSColor = red ? .systemRed : retained ? .systemBlue : .systemYellow
        note.textColor=color
        for editor in editors {
            guard editor.starts.count>=line else{continue}
            let loc=editor.starts[line-1],r=(editor.string as NSString).lineRange(for:NSRange(location:loc,length:0))
            editor.setSelectedRange(NSRange(location:loc,length:0));editor.centerSelectionInVisibleArea(nil)
            editor.layoutManager?.addTemporaryAttribute(.backgroundColor,value:color.withAlphaComponent(0.28),forCharacterRange:r)
        }
        win.makeFirstResponder(e)
        if !red {
            currentKey=key(hit);keepButton.isHidden=false
            keepButton.title=retained ? "Volver a revisar":"Conservar en azul"
            teach.title="Compilar"
            let detail=code=="3115" ? "No todas las rutas devuelven un valor. Comprueba si quien llama al método necesita el resultado." : field(hit,4).replacingOccurrences(of:"^",with:"").trimmingCharacters(in:.whitespaces)
            note.stringValue="0 errores · 🟡 \(yellow.count) pendientes · 🔵 \(blue) conservadas · Línea \(line) · \(code) · "+detail
            return
        }
        teach.title="Analizar"
        note.stringValue="🔴 \(errors.count) errores · Línea \(line) · Código \(code) · "+field(hit,4).replacingOccurrences(of:"^",with:"")
        guard line>=3,line<=e.starts.count else{return}
        let sourceText=e.string as NSString
        let start=e.starts[line-3]
        let local=NSRange(location:start,length:(line+2<e.starts.count ? e.starts[line+2]:sourceText.length)-start)
        let patterns=[
          ("SDSM",#"Return\s*\(SDSM\)\s*/\* External reference \*/\s+Arg0\s+Arg1\s+Arg2\s+Arg3\b"#,"Arg0, Arg1, Arg2, Arg3"),
          ("MDBG",#"Return\s*\(MDBG\)\s*/\* External reference \*/\s+Arg0\b"#,"Arg0"),
          ("GPLD",#"Return\s*\(GPLD\)\s*/\* External reference \*/\s+One\s+0x[0-9A-Fa-f]{2}\b"#,"One")]
        for (symbol,pattern,args) in patterns {
            let declaration="External ("+symbol+", IntObj)"
            let ext=sourceText.range(of:declaration)
            var target:NSRange
            if code=="6126" {
                target=sourceText.range(of:pattern,options:.regularExpression,range:local)
                guard target.location != NSNotFound,target.location<e.starts[line-2],NSMaxRange(target)>=e.starts[line-2] else{continue}
                let values=symbol=="GPLD" ? "One, "+String(sourceText.substring(with:target).suffix(4)):args
                proposal="Return ("+symbol+" ("+values+"))"
                reason="Return se cierra antes de recibir los argumentos. Probamos agrupar "+values+" en la llamada a "+symbol+". Confirma la firma del método en las tablas ACPI del equipo."
            } else if code=="6086",ext.location != NSNotFound,sourceText.substring(with:sourceText.lineRange(for:NSRange(location:e.starts[line-1],length:0))).contains("Return ("+symbol+" (") {
                target=ext;proposal="External ("+symbol+", MethodObj)"
                reason=symbol+" figura como entero (IntObj), pero se invoca como método. Probamos MethodObj solo en la copia. Comprueba la definición real, los argumentos y el valor devuelto antes de usar este cambio."
            } else {continue}
            trial=target
            for v in editors where NSMaxRange(target)<=v.string.utf16.count {
                v.setSelectedRange(target);v.centerSelectionInVisibleArea(nil)
            }
            teach.title="Probar cambio";why.isEnabled=true;refreshExplanation()
            note.stringValue="🔴 \(errors.count) · L\(line) · "+symbol+" · "+reason
            return
        }
    } catch {note.stringValue="No se pudo compilar con iASL de MaciASL. "+error.localizedDescription}
 }
 let bubble=NSPopover()
 lazy var why=button("¿Por qué?",#selector(showWhy))
 let languages=NSPopUpButton()
 let explanation=NSTextField(wrappingLabelWithString:"")
 let headings=["¿Por qué?","Why?","Pourquoi ?","Perché?","Warum?","Porquê?"]
 var reason=""
 func refreshExplanation(){
    let i=max(0,languages.indexOfSelectedItem)
    if i==0 {explanation.stringValue=reason;return}
    let ext=proposal.hasPrefix("External")
    let items=ext ? ["","An integer is called as a method. Verify the actual external definition before changing its type.","Un entier est appelé comme méthode. Vérifiez la définition externe avant de modifier le type.","Un intero viene chiamato come metodo. Verifica la definizione esterna prima di cambiare tipo.","Eine Ganzzahl wird als Methode aufgerufen. Prüfe die externe Definition vor der Typänderung.","Um inteiro é chamado como método. Verifique a definição externa antes de mudar o tipo."] : ["","Return closes too early. Group the arguments and verify the external method signature.","Return se ferme trop tôt. Regroupez les arguments et vérifiez la signature de la méthode.","Return si chiude troppo presto. Raggruppa gli argomenti e verifica la firma del metodo.","Return endet zu früh. Prüfe die Argumente und die Methodensignatur.","Return fecha cedo demais. Agrupe os argumentos e verifique a assinatura do método."]
    explanation.stringValue=items[i]+"\n\n"+proposal
 }
 lazy var updates=SPUStandardUpdaterController(startingUpdater:false,updaterDelegate:nil,userDriverDelegate:nil)
 @objc func checkUpdates(){updates.checkForUpdates(nil)}
 @objc func toggleDaily(_ item:NSMenuItem){
    let u=updates.updater
    u.automaticallyChecksForUpdates.toggle()
    item.state=u.automaticallyChecksForUpdates ? .on:.off
    if !u.automaticallyChecksForUpdates {u.automaticallyDownloadsUpdates=false}
    syncUpdateMenu()
 }
 func syncUpdateMenu(){
    let sub=app.mainMenu?.items.first?.submenu
    sub?.items[1].state=updates.updater.automaticallyChecksForUpdates ? .on:.off
    sub?.items[2].state=updates.updater.automaticallyDownloadsUpdates ? .on:.off
 }
 @objc func toggleDownload(){
    let u=updates.updater
    u.automaticallyChecksForUpdates=true;u.automaticallyDownloadsUpdates.toggle();syncUpdateMenu()
 }
 func setupWhy(){
    why.isEnabled=false
    let vc=NSViewController()
    vc.view=NSView(frame:NSRect(x:0,y:0,width:440,height:350))
    let heading=label("🐙  DSDT-Teacher")
    heading.font = .boldSystemFont(ofSize:19);heading.textColor = .systemTeal
    heading.frame=NSRect(x:20,y:301,width:210,height:32)
    languages.addItems(withTitles:["Español","English","Français","Italiano","Deutsch","Português"])
    languages.frame=NSRect(x:258,y:300,width:160,height:32)
    languages.selectItem(at: min(5,max(0,UserDefaults.standard.integer(forKey:"lessonLanguage"))))
    languages.target=self;languages.action = #selector(updateWhy)
    explanation.font = .systemFont(ofSize:17,weight:.medium)
    explanation.isSelectable=true;explanation.maximumNumberOfLines=0
    explanation.frame=NSRect(x:20,y:12,width:400,height:272)
    for v in [heading,languages,explanation] as [NSView]{vc.view.addSubview(v)}
    bubble.contentViewController=vc;bubble.behavior = .transient
    updateWhy()
 }
 @objc func updateWhy(){
    let i=languages.indexOfSelectedItem
    UserDefaults.standard.set(i,forKey:"lessonLanguage")
    why.title=headings[i];refreshExplanation()
 }
 @objc func showWhy(){
    if bubble.isShown {bubble.close();return}
    if busy && playing {analyze()}
    bubble.show(relativeTo:why.bounds,of:why,preferredEdge:.minY)
 }
 var cave:NSWindow?
 func openCave(){
    guard let url=Bundle.main.url(forResource:"Cueva",withExtension:"html") else{return}
    if busy && playing {analyze()}
    if let w=cave {w.makeKeyAndOrderFront(nil);return}
    let w=NSWindow(contentRect:NSRect(x:0,y:0,width:480,height:270),styleMask:[.titled,.closable,.resizable],backing:.buffered,defer:false)
    w.isReleasedWhenClosed=false;w.title="DSDT-Teacher · La cueva del pulpo";w.contentAspectRatio=NSSize(width:16,height:9)
    let web=WKWebView(frame:w.contentView!.bounds)
    w.contentView=web;w.center();cave=w
    NotificationCenter.default.addObserver(self,selector:#selector(closeCave),name:NSWindow.willCloseNotification,object:w)
    w.makeKeyAndOrderFront(nil)
    guard var html=try? String(contentsOf:url,encoding:.utf8) else{return}
    for name in ["DSL","AML","ACPI"] {
    if let icon=NSImage(contentsOfFile:"/Applications/MaciASL.app/Contents/Resources/"+name+".icns"),let data=icon.tiffRepresentation,let png=NSBitmapImageRep(data:data)?.representation(using:.png,properties:[:]){
        html=html.replacingOccurrences(of:name+"_ICON_SOURCE",with:"data:image/png;base64,"+png.base64EncodedString())
    }
    }
    web.loadHTMLString(html,baseURL:nil)
 }
 @objc func closeCave(_ n:Notification){
    NotificationCenter.default.removeObserver(self,name:NSWindow.willCloseNotification,object:cave)
    cave?.contentView=nil;cave=nil
 }
 func start(){
    setupWhy()
    win.title="DSDT-Teacher 0.1.2 · Beta";win.delegate=self;win.minSize=NSSize(width:800,height:450)
    win.setFrame(win.frame.intersectionSizeLimited(),display:false);win.center()
    let menu=NSMenu()
    for (name,items) in [("DSDT-Teacher",[("Salir de DSDT-Teacher","terminate:","q")]),("Archivo",[("Abrir original…","original","o"),("Guardar copia…","save","s")]),("Edición",[("Deshacer","undo:","z"),("Rehacer","redo:","Z"),("Cortar","cut:","x"),("Copiar","copy:","c"),("Pegar","paste:","v"),("Seleccionar todo","selectAll:","a")])]{
        let sub=NSMenu(title:name);menu.addItem(withTitle:name,action:nil,keyEquivalent:"").submenu=sub
        for (t,s,k) in items {let item=sub.addItem(withTitle:t,action:NSSelectorFromString(s),keyEquivalent:k);if name=="Archivo"{item.target=self}}
    }
    app.mainMenu=menu
    let sub=menu.items[0].submenu!
    for (i,pair) in [("Buscar actualizaciones…",#selector(checkUpdates)),("Buscar cada día",#selector(toggleDaily(_:))),("Descargar actualizaciones automáticamente",#selector(toggleDownload))].enumerated(){
        sub.insertItem(withTitle:pair.0,action:pair.1,keyEquivalent:"",at:i).target=self
    }
    sub.insertItem(.separator(),at:3)
    updates.startUpdater();syncUpdateMenu()
    let icon=OctopusButton();icon.show={ [weak self] in self?.openCave() };icon.image=Bundle.main.url(forResource:"Pulpo-blanco",withExtension:"svg").flatMap{NSImage(contentsOf:$0)};icon.imageScaling = .scaleProportionallyUpOrDown
    icon.widthAnchor.constraint(equalToConstant:30).isActive=true;icon.heightAnchor.constraint(equalToConstant:30).isActive=true
    let brand=label("DSDT-Teacher");brand.font = .boldSystemFont(ofSize:14)
    let top=NSStackView(views:[icon,brand,NSView(),button("Abrir original…",#selector(original)),teach,acceptButton,cancelButton,button("Guardar copia…",#selector(save))])
    header=top;keepButton.isHidden=true;acceptButton.isHidden=true;cancelButton.isHidden=true
    for case let b as NSButton in top.arrangedSubviews{b.controlSize = .small;b.font = .systemFont(ofSize:11)}
    speed.addItems(withTitles:["0,1×","0,25×","0,5×","1×","2×","4×"]);speed.selectItem(at:1);speed.controlSize = .small
    note.maximumNumberOfLines=2;note.lineBreakMode = .byWordWrapping;note.textColor = .systemTeal;note.heightAnchor.constraint(equalToConstant:32).isActive=true
    let main=NSStackView();main.distribution = .fillEqually;main.spacing=1
    for i in 0...1 {
        let scroll=NSScrollView();scroll.hasVerticalScroller=true;scroll.hasHorizontalScroller=true;scroll.borderType = .noBorder
        let e=editors[i];_ = e.layoutManager;e.frame=NSRect(x:0,y:0,width:800,height:500)
        e.maxSize=NSSize(width:1000000,height:10000000);e.isVerticallyResizable=true;e.isHorizontallyResizable=true
        e.textContainer?.widthTracksTextView=false;e.textContainer?.containerSize=e.maxSize
        e.textContainerInset=NSSize(width:62,height:8)
        e.autoresizingMask=[.width];e.isRichText=false;e.isEditable=false;e.allowsUndo=true;e.backgroundColor=bg;e.font=font;e.textColor = .white
        e.isAutomaticQuoteSubstitutionEnabled=false;e.isAutomaticDashSubstitutionEnabled=false;e.isAutomaticTextReplacementEnabled=false
        e.delegate=self;scroll.documentView=e
        let col=NSStackView(views:[titles[i],scroll]);col.orientation = .vertical;col.alignment = .leading
        scroll.widthAnchor.constraint(equalTo:col.widthAnchor).isActive=true
        titles[i].widthAnchor.constraint(lessThanOrEqualTo:col.widthAnchor).isActive=true
        main.addArrangedSubview(col)
    }
    mode.addItems(withTitles:["DSDT · Corregir","SSDT · Mejorar"]);mode.target=self;mode.action = #selector(changeMode)
    findings.target=self;findings.action = #selector(selectFinding)
    let review=NSStackView(views:[mode,label("Diagnósticos y revisión"),findings])
    findings.setContentHuggingPriority(.defaultLow,for:.horizontal)
    findings.setContentCompressionResistancePriority(.defaultLow,for:.horizontal)
    let footer=NSStackView(views:[why,keepButton,status,NSView(),label("Velocidad"),speed])
    let root=NSStackView(views:[top,review,main,note,footer]);root.orientation = .vertical;root.spacing=6;root.translatesAutoresizingMaskIntoConstraints=false
    let v=win.contentView!;v.addSubview(root)
    for row in [top,review,main,note,footer]{row.widthAnchor.constraint(equalTo:root.widthAnchor).isActive=true}
    NSLayoutConstraint.activate([root.topAnchor.constraint(equalTo:v.topAnchor,constant:10),root.bottomAnchor.constraint(equalTo:v.bottomAnchor,constant:-12),root.leadingAnchor.constraint(equalTo:v.leadingAnchor,constant:12),root.trailingAnchor.constraint(equalTo:v.trailingAnchor,constant:-12)])
    win.makeKeyAndOrderFront(nil);app.activate(ignoringOtherApps:true)
 }
 func load(_ url:URL,_ side:Int){
    do{
        let text=try String(contentsOf:url,encoding:.utf8).replacingOccurrences(of:"\r\n",with:"\n")
        guard !text.utf8.contains(0) else{throw CocoaError(.fileReadCorruptFile)}
        let attr=NSMutableAttributedString(string:text,attributes:[.font:font,.foregroundColor:NSColor.white])
        let colors:[NSColor]=[.systemGreen,.systemRed,.systemCyan,.systemPurple]
        let regex=try NSRegularExpression(pattern:#"(/\*[\s\S]*?\*/|//[^\n]*)|("[^"\n]*")|\b(DefinitionBlock|External|Device|Scope|Method|Name|Return|If|Else|Store|Package|Buffer|OperationRegion|Field|Processor|Notify|While)\b|\b(0x[\dA-Fa-f]+|One|Zero)\b"#)
        regex.enumerateMatches(in:text,range:NSRange(location:0,length:attr.length)){m,_,_ in
            if let m=m {for i in 1...4 where m.range(at:i).location != NSNotFound {attr.addAttribute(.foregroundColor,value:colors[i-1],range:m.range)}}
        }
        kept.removeAll();editors[1].isEditable=true; if side==0{paths=[url]}else{paths=Array(paths.prefix(1))+[url]}
        for i in side...1{
            let e=editors[i];e.textStorage?.setAttributedString(attr);e.indexLines();e.setSelectedRange(NSRange(location:0,length:0));e.scroll(.zero);e.undoManager?.removeAllActions()
            titles[i].stringValue=(i==0 ? "Original · Solo lectura" : "Modificación · Editable")+"   /   "+url.lastPathComponent
        }
        mode.selectItem(at:text.range(of:#"(?i)DefinitionBlock\s*\(\s*"[^"]*"\s*,\s*"SSDT""#,options:.regularExpression) == nil ? 0:1)
        resetLesson();dirty=false;win.isDocumentEdited=false;update()
    }catch{NSAlert(error:error).runModal()}
 }
 func update(){status.stringValue="Original   \(editors[0].starts.count) líneas      Copia   \(editors[1].starts.count) líneas"+(dirty ? "   ·   Cambios sin guardar":"")}
 func textDidChange(_ notification:Notification){if busy || pending != nil{return};resetLesson();dirty=true;win.isDocumentEdited=true;update()}
 func discard()->Bool{if busy{return false};if !dirty && pending == nil{return true};let a=NSAlert();a.messageText="¿Descartar los cambios de la copia?";a.addButton(withTitle:"Cancelar");a.addButton(withTitle:"Descartar");return a.runModal() == .alertSecondButtonReturn}
 func windowShouldClose(_ sender:NSWindow)->Bool{discard()}
 func windowWillClose(_ notification:Notification){dirty=false;app.terminate(nil)}
 func choose(_ side:Int){
    if side==1 && paths.isEmpty {status.stringValue="Abre primero el original";return}
    let p=NSOpenPanel();p.allowedContentTypes=["dsl","asl"].compactMap{UTType(filenameExtension:$0)}
    if p.runModal() == .OK,let url=p.url,discard(){load(url,side)}
 }
 @objc func original(){if pending != nil || busy{return};choose(0)}
 @objc func compare(){choose(1)}
 @objc func save(){if pending != nil || busy{return}
    let p=NSSavePanel();p.nameFieldStringValue=mode.indexOfSelectedItem==1 ? "SSDT-copia.dsl":"DSDT-copia.dsl"
    if p.runModal() == .OK,let url=p.url{
        if paths.contains(where:{$0.resolvingSymlinksInPath().path.caseInsensitiveCompare(url.resolvingSymlinksInPath().path) == .orderedSame}){status.stringValue="Elige otro nombre para proteger los archivos de entrada";return}
        do{try editors[1].string.write(to:url,atomically:true,encoding:.utf8);resetLesson();dirty=false;win.isDocumentEdited=false;update()}catch{NSAlert(error:error).runModal()}
    }
 }
}
extension NSRect {func intersectionSizeLimited()->NSRect{var r=self;if let s=NSScreen.main?.visibleFrame{r.size.width=min(width,s.width-20);r.size.height=min(height,s.height-60)};return r}}
extension Teacher:NSApplicationDelegate{
 func applicationShouldTerminate(_ sender:NSApplication)->NSApplication.TerminateReply{discard() ? .terminateNow:.terminateCancel}
}
let teacher=Teacher();app.delegate=teacher;teacher.start()
if let path=CommandLine.arguments.dropFirst().first,path.hasSuffix(".dsl"){teacher.load(URL(fileURLWithPath:path),0)}
app.run()
