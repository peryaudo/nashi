// SPDX-License-Identifier: Apache-2.0
// The names of SystemIconTable.swift without a recorded size, then those of
// docs/spec/UIKit/common-symbol-candidates.tsv.
let names = """
    cart map wallet.fill code.on.square pc pencil.and.outline percent pills radio rainbow receipt info fan figure
    football forward greaterthan lessthan grid sleep space sum table target abc accessibility alt option command
    control app note lane location microphone touchid tv volume clear clipboard creditcard dial.max display document
    dog cat drop asterisk baseball basketball bus car case character.cursor.ibeam envelope.fill message.fill
    cart.fill doc.fill map.fill 4k.tv 4k.tv.fill a.magnify airplane airplane.arrival airplane.departure airplayaudio
    airplayvideo airpods alarm alarm.fill alarm.waves.left.and.right ant.fill app.gift appletv apps.ipad aqi.medium
    archivebox.fill.badge arrow.backward.circle arrow.backward.circle.fill arrow.counterclockwise.circle
    arrow.down.backward arrow.down.doc.fill arrow.down.forward arrow.down.left arrow.down.left.and.arrow.up.right
    arrow.forward.circle arrow.forward.circle.fill arrow.left.and.right arrow.left.circle arrow.left.circle.fill
    arrow.merge arrow.right.circle arrow.right.circle.fill arrow.right.square arrow.triangle.branch
    arrow.triangle.merge arrow.triangle.swap arrow.triangle.turn.up.right.circle
    arrow.triangle.turn.up.right.circle.fill arrow.triangle.turn.up.right.diamond
    arrow.triangle.turn.up.right.diamond.fill arrow.turn.left.up arrow.turn.right.up arrow.turn.up.right
    arrow.up.and.down arrow.up.backward arrow.up.doc arrow.up.doc.fill arrow.up.left
    arrow.up.left.and.down.right.magnifyingglass arrow.up.message arrowshape.backward arrowshape.forward
    arrowshape.left arrowshape.right arrowshape.turn.up.forward arrowshape.turn.up.forward.fill
    arrowshape.turn.up.right arrowshape.turn.up.right.fill arrowshape.up av.remote av.remote.fill backpack
    backpack.fill backward backward.fill backward.frame backward.frame.fill bag bag.badge.plus bag.fill balloon
    balloon.2 bandage banknote barcode barcode.viewfinder baseball.fill basket basket.fill basketball.fill bathtub
    bathtub.fill battery.0 battery.0percent battery.25 battery.25percent battery.50 battery.50percent battery.75
    battery.75percent beach.umbrella beach.umbrella.fill bed.double bed.double.fill bell.badge.slash bicycle
    birthday.cake.fill bitcoinsign bluetooth bolt.badge.a bolt.badge.a.fill bolt.car bolt.car.fill bolt.circle
    bolt.circle.fill bolt.slash bolt.slash.fill book.closed.fill book.fill book.pages.fill bookmark.slash.fill brain
    brain.fill brain.head.profile brain.head.profile.fill briefcase.fill bubble bubble.fill bubble.middle.bottom
    bubble.middle.bottom.fill building building.fill bus.fill cable.connector cablecar calendar.badge.checkmark
    calendar.badge.exclamationmark calendar.badge.minus calendar.day.timeline.leading calendar.day.timeline.left
    camera.aperture camera.filters camera.macro.fill camera.metering.center.weighted camera.rotate
    camera.rotate.fill camera.shutter.button camera.shutter.button.fill camera.viewfinder capsule.fill
    captions.bubble.fill car.2 car.fill carrot carrot.fill cart.badge.minus cart.badge.minus.fill cart.badge.plus
    cart.badge.plus.fill chair chair.fill characters.uppercase chart.dots.scatter chart.line.downtrend.xyaxis
    chart.line.flattrend.xyaxis chart.pie chart.xyaxis.line checklist checklist.rtl checkmark.bubble
    checkmark.bubble.fill checkmark.message checkmark.seal.trianglebadge checkmark.shield.fill
    checkmark.shield.lefthalf.filled checkmark.square.stack checkmark.square.stack.fill chevron.backward.2
    chevron.backward.circle.fill chevron.compact.down chevron.compact.left chevron.compact.right
    chevron.down.circle.fill chevron.forward.2 chevron.forward.circle chevron.forward.circle.fill
    chevron.left.circle chevron.left.circle.fill chevron.right.circle chevron.right.circle.fill chevron.up.2
    circle.dashed clipboard.fill clock.arrow.circlepath.fill clock.badge.checkmark clock.badge.exclamationmark
    cloud.bolt.fill cloud.bolt.rain cloud.bolt.rain.fill cloud.drizzle cloud.drizzle.fill cloud.fill cloud.fog
    cloud.fog.fill cloud.hail cloud.hail.fill cloud.heavyrain cloud.heavyrain.fill cloud.moon cloud.moon.fill
    cloud.rain cloud.rain.fill cloud.sleet cloud.sleet.fill cloud.snow cloud.snow.fill cloud.sun.fill computermouse
    computermouse.fill contacts cpu cpu.fill creditcard.fill cricket.ball crop.rotate cross cross.case
    cross.case.fill crown.fill cube.box cube.box.fill cube.fill cube.transparent cup.and.saucer decrease.indent
    delete.right desktopcomputer desktopcomputer.fill dial.low dial.min die.face.5 die.face.5.fill doc.append
    doc.badge.arrow.down doc.badge.clock doc.badge.ellipsis doc.on.clipboard.fill doc.text.below.ecg dock.rectangle
    document.badge.plus document.badge.plus.fill document.fill document.on.document.fill document.viewfinder
    document.viewfinder.fill dollarsign dollarsign.circle dot.radiowaves.left.and.right drop.degreesign
    drop.degreesign.fill dumbbell dumbbell.fill ear ear.badge.waveform earbuds earbuds.fill ellipsis.message
    ellipsis.message.fill ellipsis.rectangle ellipsis.vertical.bubble envelope.arrow.triangle.branch
    envelope.badge.fill envelope.open.fill equal eraser eraser.fill eurosign exclamationmark
    exclamationmark.arrow.triangle.2.circlepath exclamationmark.icloud exclamationmark.octagon.fill
    exclamationmark.shield exclamationmark.square exclamationmark.square.fill externaldrive.badge.checkmark
    externaldrive.badge.plus eye.fill eye.slash.fill eyedropper eyedropper.halffull eyeglasses face.dashed
    face.smiling.fill fan.fill ferry ferry.fill figure.2.and.child.holdinghands figure.and.child.holdinghands
    figure.arms.open figure.baseball figure.basketball figure.child figure.golf figure.gymnastics figure.hiking
    figure.kayaking figure.martial.arts figure.mind.and.body figure.outdoor.cycle figure.pool.swim figure.roll
    figure.run figure.skating figure.skiing.downhill figure.snowboarding figure.soccer figure.stand
    figure.strengthtraining.traditional figure.surfing figure.tennis figure.walk figure.yoga film.stack
    film.stack.fill fish fish.fill flag.2.crossed flag.checkered flip.horizontal folder.badge.questionmark
    folder.badge.questionmark.fill folder.fill.badge.minus folder.fill.badge.plus football.fill forward.frame
    forward.frame.fill francsign fuelpump fuelpump.fill function gamecontroller gamecontroller.fill gauge
    gauge.open.with.lines.needle.33percent gear.badge gear.badge.checkmark giftcard giftcard.fill
    globe.asia.australia globe.central.south.asia globe.desk gobackward.30 gobackward.5 goforward.30 goforward.5
    graduationcap hammer.fill hand.point.down hand.point.left hand.point.right hand.point.up hand.raised.app
    hand.raised.fingers.spread hand.raised.fingers.spread.fill hands.and.sparkles hands.and.sparkles.fill hands.clap
    headphones headset headset.fill heart.text.clipboard hexagon hexagon.fill hifispeaker.fill homepod homepod.fill
    hourglass hourglass.bottom house.and.flag house.lodge house.lodge.fill humidity humidity.fill hurricane
    increase.indent indianrupeesign info.bubble ipad ipad.and.iphone ipad.and.iphone.fill ipad.fill ipad.landscape
    iphone.and.arrow.forward iphone.gen3 iphone.gen3.fill iphone.radiowaves.left.and.right iphone.slash
    key.radiowaves.forward keyboard.chevron.compact.down keyboard.chevron.compact.down.fill ladybug lamp.desk
    lamp.desk.fill lamp.floor lamp.floor.fill lanyardcard lanyardcard.fill laptopcomputer laptopcomputer.fill lasso
    leaf.fill lessthan.circle lightbulb.fill lightbulb.slash lightbulb.slash.fill line.horizontal.3 link.badge.minus
    lirasign list.bullet.clipboard list.bullet.clipboard.fill list.number list.star list.triangle livephoto.play
    location.north location.north.fill location.slash location.viewfinder lock.icloud lock.icloud.fill
    lock.open.fill lock.shield.fill lock.slash lungs lungs.fill macbook macbook.fill macwindow magazine
    magazine.fill magicmouse magicmouse.fill mail.fill mailbox mailbox.fill mappin mappin.slash mappin.slash.fill
    medal medal.fill megaphone megaphone.fill memorychip memorychip.fill menubar.rectangle message.badge
    message.badge.fill mic.badge.plus mic.slash mic.slash.fill microwave microwave.fill minus.diamond
    minus.magnifyingglass moon.stars moon.stars.fill moon.zzz moped moped.fill motorcycle mountain.2 movieclapper
    movieclapper.fill mug mug.fill multiply.square multiply.square.fill music.mic music.note.list
    music.quarternote.3 newspaper.fill nosign note.text.badge.plus note.text.badge.plus.fill octagon octagon.fill
    oven oven.fill paintbrush paintbrush.fill paintbrush.pointed paintbrush.pointed.fill parkingsign pause.rectangle
    pawprint pawprint.fill pencil.and.ruler pencil.and.ruler.fill pencil.tip pentagon pentagon.fill percent.ar
    person.2.badge.gearshape person.2.gobackward person.and.arrow.left.and.arrow.right
    person.and.arrow.left.and.arrow.right.fill person.badge.clock person.badge.gearshape
    person.badge.shield.checkmark person.badge.shield.checkmark.fill person.circle person.crop.circle.badge.minus
    person.crop.rectangle person.crop.rectangle.fill person.crop.square person.crop.square.fill
    person.crop.square.filled.and.at.rectangle person.crop.square.filled.and.at.rectangle.fill
    person.fill.badge.minus person.fill.slash person.fill.turn.right person.fill.xmark person.icloud
    person.text.rectangle.fill person.wave.2 person.wave.2.fill personalhotspot phone.arrow.down.left
    phone.arrow.up.right phone.badge.plus phone.badge.plus.fill phone.connection phone.connection.fill phone.down
    phone.down.fill phone.fill photo.artframe photo.badge.checkmark photo.tv pianokeys pianokeys.fill pill pill.fill
    play.circle.badge play.slash play.slash.fill play.square play.square.fill play.square.stack
    play.square.stack.fill playpause playpause.fill plus.app plus.app.fill plus.bubble.fill plus.diamond
    plus.diamond.fill plus.forwardslash.minus plus.magnifyingglass plus.rectangle.on.rectangle plus.viewfinder
    popcorn popcorn.fill power powerplug powerplug.fill printer printer.dotmatrix printer.dotmatrix.fill
    printer.fill printer.filled.and.paper progress.indicator puzzlepiece puzzlepiece.extension
    puzzlepiece.extension.fill puzzlepiece.fill questionmark.app.fill questionmark.bubble questionmark.bubble.fill
    questionmark.circle.dashed questionmark.diamond questionmark.square questionmark.square.fill quote.closing
    record.circle.fill rectangle.3.group rectangle.3.group.fill rectangle.and.paperclip rectangle.badge.checkmark
    rectangle.badge.plus rectangle.dashed rectangle.fill rectangle.grid.1x3 rectangle.inset.filled
    rectangle.inset.filled.and.person.filled rectangle.split.1x2 rectangle.split.1x2.fill rectangle.split.3x1
    rectangle.split.3x1.fill refrigerator refrigerator.fill return road.lanes rosette rosette.fill rotate.left
    rotate.left.fill rotate.right rotate.right.fill rss rublesign ruler ruler.fill sailboat scalemass scalemass.fill
    scissors scooter scope.fill screwdriver sdcard sdcard.fill seal sensor.tag.radiowaves.forward
    sensor.tag.radiowaves.forward.fill shield.fill shield.slash.fill shippingbox.fill shower sidebar.leading
    sidebar.squares.left sidebar.trailing signpost.right signpost.right.fill simcard simcard.fill
    slider.horizontal.below.rectangle slider.vertical.3 snowflake soccerball sofa sofa.fill sparkles.tv
    speaker.minus speaker.plus speaker.wave.1 speaker.wave.1.fill speaker.zzz speedometer sportscourt
    sportscourt.fill square.dashed square.fill star.circle.fill star.leadinghalf.filled staroflife staroflife.fill
    steeringwheel sterlingsign stethoscope stop stop.circle.fill stopwatch stopwatch.fill suitcase.fill
    suitcase.rolling suitcase.rolling.fill sunrise.fill sunset.fill switch.programmable syringe syringe.fill
    takeoutbag.and.cup.and.straw takeoutbag.and.cup.and.straw.fill teletype tennis.racket tennisball tennisball.fill
    tent text.aligncenter text.alignright text.badge.plus text.badge.xmark text.bubble.rtl text.insert text.justify
    text.justify.right text.quote textformat.123 textformat.alt theatermasks theatermasks.fill thermometer
    thermometer.fill thermometer.medium thermometer.snowflake thermometer.sun ticket ticket.fill togglepower toilet
    toolbox toolbox.fill tornado tortoise.fill train.side.front.car train.side.front.car.fill tram tram.fill
    trash.slash.fill tray.2 tray.2.fill tray.and.arrow.down tray.and.arrow.down.fill tray.and.arrow.up.fill tree
    triangle trophy.fill truck.box truck.box.fill tshirt tshirt.fill tv.slash tv.slash.fill umbrella umbrella.fill
    underline video.badge.plus video.badge.plus.fill volleyball volleyball.fill wallet.bifold wallet.bifold.fill
    wand.and.rays washer washer.fill water.waves waterbottle waterbottle.fill wave.3.left wave.3.right
    waveform.path.ecg wifi.router wifi.router.fill wind wineglass wineglass.fill wonsign wrench wrench.adjustable
    wrench.and.screwdriver wrench.fill xmark.app xmark.app.fill xmark.diamond xmark.octagon xmark.seal yensign
    """.split(whereSeparator: \.isWhitespace).map(String.init)
