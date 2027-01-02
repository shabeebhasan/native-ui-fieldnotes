package dev.fieldnotes

import android.content.Context
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import androidx.activity.compose.BackHandler
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts.PickVisualMedia
import androidx.compose.animation.*
import androidx.compose.animation.core.tween
import androidx.compose.foundation.*
import androidx.compose.foundation.selection.toggleable
import androidx.compose.foundation.selection.triStateToggleable
import androidx.compose.ui.state.ToggleableState
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.material3.adaptive.navigationsuite.NavigationSuiteScaffold
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.*
import androidx.compose.ui.graphics.*
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.semantics.*
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.*

private val titles = mapOf(1 to "Night radio",3 to "Focus the cover",4 to "Clear controls",
    5 to "Saved selection",6 to "Adaptive library",7 to "Cover studio",8 to "1,000 episodes",
    9 to "Search sessions",10 to "Shared artwork",11 to "Startup journey",14 to "Wrap the filters",
    16 to "Reorder the queue", 19 to "Saffron delivery", 24 to "Select available seats", 26 to "Stuck at zero?",
    28 to "Where did the time go?")
private val albums = listOf("Afterglow","Blue hour","Low tide","First light","Night train","Sundial")
private val mint = Color(0xFF80EDD1)
private val navy = Color(0xFF0A1020)

@Composable
fun Studies(initial: Int, capture: Boolean) {
    var id by rememberSaveable { mutableIntStateOf(initial.takeIf { it in titles } ?: 0) }
    BackHandler(id != 0) { id = 0 }
    Surface(Modifier.fillMaxSize(), color = navy, contentColor = Color.White) {
        when(id) {
            1,4 -> PlayerStudy()
            6 -> Library()
            19 -> SaffronRide()
            else -> Column(Modifier.safeDrawingPadding().padding(22.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp)) {
                Text("FIELDNOTES    /    %02d".format(id), color=mint, style=MaterialTheme.typography.labelLarge)
                Text(titles[id] ?: "Native UI",style=MaterialTheme.typography.headlineLarge)
                when(id) {
                    3 -> Frost(capture)
                    5 -> Selection()
                    7 -> Picker()
                    8 -> Episodes()
                    9 -> Search(capture)
                    10 -> Artwork(capture)
                    11 -> Journey(capture)
                    14 -> FilterStudy(capture)
                    16 -> QueueStudy(capture)
                    24 -> SeatStudy(capture)
                    26 -> ImportStudy(capture)
                    28 -> TrackWidthStudy(capture)
                    else -> LazyColumn { items(titles.keys.toList()) { key ->
                        TextButton({ id = key },Modifier.fillMaxWidth()) { Text("%02d    ".format(key)+titles.getValue(key)) }
                    } }
                }
            }
        }
    }
}

@Composable
private fun Cover(index:Int, modifier:Modifier) {
    Canvas(modifier.clip(RoundedCornerShape(20.dp))) {
        val pair = listOf(0xFF5B42D8 to 0xFFFF476A,0xFF0452AF to 0xFF16D6AA,0xFF9B3EB2 to 0xFFFF8620)[index%3]
        drawRect(Brush.linearGradient(listOf(Color(pair.first),Color(pair.second))))
        val d = size.minDimension
        drawCircle(Color(0xFFFFDE66),d*.33f)
        repeat(8) {
            drawCircle(Color.White.copy(alpha=.72f),d*(.20f+it*.055f),center+Offset(d*.24f,d*.25f),
                style=androidx.compose.ui.graphics.drawscope.Stroke(1.dp.toPx()))
        }
    }
}

@Composable
private fun Frost(capture:Boolean) {
    var mode by rememberSaveable { mutableIntStateOf(2) }
    LaunchedEffect(capture) {
        if(capture) for(i in listOf(0,1,2)) { delay(1600);mode=i }
    }
    val blur = if(Build.VERSION.SDK_INT >= 31) Modifier.blur(10.dp) else Modifier
    Box(Modifier.fillMaxWidth().height(300.dp).clip(RoundedCornerShape(20.dp))
        .then(if(mode==0) blur else Modifier)) {
        Cover(0,Modifier.matchParentSize().then(if(mode==1) blur else Modifier))
        Column(Modifier.align(Alignment.BottomCenter).fillMaxWidth().padding(16.dp)
            .background(navy.copy(alpha=if(mode==2 || Build.VERSION.SDK_INT<31) 1f else .74f),
                RoundedCornerShape(18.dp)).padding(18.dp)) {
            Text("Afterglow",style=MaterialTheme.typography.titleLarge)
            Text("01:24    /    03:50",color=mint)
        }
    }
    Text(if(Build.VERSION.SDK_INT<31) "Solid fallback · Android 11 or earlier" else "Choose a layer to filter")
    Row(horizontalArrangement=Arrangement.spacedBy(6.dp)) {
        listOf("Whole","Cover","Solid").forEachIndexed { i,s ->
            FilterChip(mode==i,{mode=i},{Text(s)})
        }
    }
}

@Composable
private fun Selection() {
    val prefs=LocalContext.current.getSharedPreferences("library",Context.MODE_PRIVATE)
    var current by rememberSaveable { mutableIntStateOf(0) }
    var saved by remember { mutableIntStateOf(prefs.getInt("favorite",-1)) }
    Cover(current,Modifier.fillMaxWidth().height(250.dp))
    Text(albums[current])
    Button({current=(current+1)%albums.size}) { Text("Next album") }
    Button({saved=current;prefs.edit().putInt("favorite",saved).apply()}) { Text("Save favorite") }
    Text("Saved · "+(albums.getOrNull(saved)?:"None"))
}

@Composable
private fun Library() {
    var selected by rememberSaveable { mutableIntStateOf(0) }
    NavigationSuiteScaffold(navigationSuiteItems={
        albums.take(3).forEachIndexed { index,title ->
            item(selected=selected==index,onClick={selected=index},icon={Text("0${index+1}")},label={Text(title)})
        }
    }) {
        Column(Modifier.safeDrawingPadding().padding(24.dp)) {
            Text(albums[selected],style=MaterialTheme.typography.headlineMedium)
            Cover(selected,Modifier.padding(top=20.dp).fillMaxWidth().height(280.dp))
        }
    }
}

@Composable
private fun Picker() {
    val resolver=LocalContext.current.contentResolver
    var uri by remember { mutableStateOf<Uri?>(null) }
    var image by remember { mutableStateOf<ImageBitmap?>(null) }
    var status by remember { mutableStateOf("Choose artwork") }
    val picker=rememberLauncherForActivityResult(PickVisualMedia()) { if(it!=null) uri=it }
    LaunchedEffect(uri) {
        val source=uri ?: return@LaunchedEffect
        status="Loading…"
        try {
            image=withContext(Dispatchers.IO) {
                val opts=BitmapFactory.Options().apply { inJustDecodeBounds=true }
                resolver.openInputStream(source)?.use { BitmapFactory.decodeStream(it,null,opts) }
                opts.inJustDecodeBounds=false
                while(maxOf(opts.outWidth,opts.outHeight)/opts.inSampleSize>1200) opts.inSampleSize*=2
                resolver.openInputStream(source)?.use { BitmapFactory.decodeStream(it,null,opts) }?.asImageBitmap()
            }
            status=if(image==null) "Cannot read image" else "Preview ready"
        } catch(e:CancellationException) { throw e } catch(e:Exception) { status="Try another photo" }
    }
    image?.let { Image(it,"Album preview",Modifier.height(260.dp)) }
    Text(status)
    Button({picker.launch(PickVisualMediaRequest(PickVisualMedia.ImageOnly))}) { Text("Choose photo") }
}

@Composable
private fun Episodes() {
    var eager by rememberSaveable { mutableStateOf(false) }
    TextButton({eager=!eager}) { Text(if(eager) "Use lazy rows" else "Build all rows") }
    if(eager) Column(Modifier.verticalScroll(rememberScrollState())) { repeat(1000) { Episode(it) } }
    else LazyColumn { items(1000,key={it}) { Episode(it) } }
}
@Composable
private fun Episode(i:Int) {
    Row(Modifier.fillMaxWidth().padding(vertical=6.dp),verticalAlignment=Alignment.CenterVertically) {
        Cover(i,Modifier.size(64.dp))
        Text(albums[i%albums.size],Modifier.padding(start=14.dp).weight(1f))
        Text("#%04d".format(i+1),color=mint)
    }
}

@Composable
private fun Search(capture:Boolean) {
    var query by rememberSaveable { mutableStateOf("") }
    var results by remember { mutableStateOf(albums) }
    var busy by remember { mutableStateOf(false) }
    LaunchedEffect(capture) {
        if(capture) { delay(1200);query="a";delay(320);query="blue";delay(1700);query="night" }
    }
    LaunchedEffect(query) {
        val key=query.trim()
        busy=key.isNotEmpty()
        if(busy) delay(if(key.length==1) 2200 else 450)
        ensureActive()
        results=albums.filter { it.contains(key,true) }
        busy=false
    }
    OutlinedTextField(query,{query=it},label={Text("Find an album")},singleLine=true,modifier=Modifier.fillMaxWidth())
    if(busy) LinearProgressIndicator(Modifier.fillMaxWidth())
    else if(results.isEmpty()) Text("No matches")
    else LazyColumn { items(results,key={it}) { Episode(albums.indexOf(it)) } }
}

@OptIn(ExperimentalSharedTransitionApi::class)
@Composable
private fun Artwork(capture:Boolean) {
    var selected by rememberSaveable { mutableStateOf<Int?>(null) }
    BackHandler(selected!=null) { selected=null }
    LaunchedEffect(capture) { if(capture) { delay(1500);selected=1;delay(2400);selected=null } }
    SharedTransitionLayout {
        AnimatedContent(selected,label="cover") { detail ->
            Column(verticalArrangement=Arrangement.spacedBy(14.dp)) {
                for(i in if(detail==null) listOf(0,1,2) else listOf(detail)) {
                    Cover(i,Modifier.sharedElement(rememberSharedContentState("art-$i"),this@AnimatedContent,
                        boundsTransform={_,_-> tween(520) }).fillMaxWidth()
                        .height(if(detail==null) 108.dp else 320.dp)
                        .clickable { selected=if(detail==null) i else null }
                        .semantics { contentDescription=albums[i] })
                    Text(albums[i],style=MaterialTheme.typography.titleMedium)
                }
            }
        }
    }
}

@Composable
private fun Journey(capture:Boolean) {
    val list=rememberLazyListState()
    LaunchedEffect(capture) {
        if(capture) { delay(1300); list.animateScrollToItem(12);delay(1600);list.animateScrollToItem(30) }
    }
    Text("Library   /   1,000 tracks",color=mint)
    LazyColumn(state=list) { items(1000,key={it}) { Episode(it) } }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun FilterStudy(capture: Boolean) {
    val genres = listOf("Ambient", "Soul", "Indie rock", "Jazz", "Electronic", "Field recordings")
    var selected by rememberSaveable { mutableStateOf("Jazz") }
    var width by rememberSaveable { mutableFloatStateOf(340f) }
    LaunchedEffect(capture) {
        if (capture) repeat(12) {
            for (limit in listOf(340f, 230f, 180f, 270f)) {
                width = limit
                delay(2000)
            }
        }
    }
    Column(Modifier.verticalScroll(rememberScrollState()),
        verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Text("Listening mode  ·  $selected", color = mint)
        Text("Width limit  ·  ${width.toInt()} dp")
        Slider(value = width, onValueChange = { width = it },
            valueRange = 180f..340f, steps = 15,
            modifier = Modifier.semantics { contentDescription = "Filter panel width" })
        FlowRow(
            modifier = Modifier.widthIn(max = width.dp).fillMaxWidth()
                .background(Color(0xFF19243A), RoundedCornerShape(20.dp)).padding(12.dp),
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            genres.forEach { genre ->
                FilterChip(
                    selected = genre == selected,
                    onClick = { selected = genre },
                    label = { Text(genre) },
                    colors = FilterChipDefaults.filterChipColors(
                        selectedContainerColor = mint, selectedLabelColor = navy
                    )
                )
            }
        }
        Text("Choose a genre and resize the panel. The selected chip follows its label.")
    }
}

private data class QueueAlbum(val id: Long, val name: String, val tracks: Int)

@Composable
private fun QueueStudy(capture: Boolean) {
    val catalog = remember {
        listOf(QueueAlbum(41, "Afterglow", 8), QueueAlbum(52, "Blue hour", 12),
            QueueAlbum(63, "Low tide", 9))
    }
    var offset by rememberSaveable { mutableIntStateOf(0) }
    fun rotate() { offset = (offset + 1) % catalog.size }
    val queue = catalog.drop(offset) + catalog.take(offset)
    LaunchedEffect(capture) {
        if (capture) repeat(60) {
            delay(2000)
            rotate()
        }
    }
    Button(onClick = { rotate() }, colors = ButtonDefaults.buttonColors(
        containerColor = mint, contentColor = navy)) { Text("Move first to end") }
    Text("Tap any album to show its track count. Move the queue and follow the open row.")
    LazyColumn(verticalArrangement = Arrangement.spacedBy(10.dp)) {
        itemsIndexed(queue, key = { _, album -> album.id }) { index, album ->
            var open by rememberSaveable { mutableStateOf(index == 1) }
            Column(Modifier.fillMaxWidth()
                .background(if (open) Color(0xFF124340) else Color(0xFF19243A),
                    RoundedCornerShape(18.dp))
                .clickable(onClickLabel = if (open) "Hide details" else "Show details") {
                    open = !open
                }.padding(16.dp)) {
                Row(verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(14.dp)) {
                    Text("0${index + 1}", color = mint)
                    Cover(catalog.indexOf(album), Modifier.size(54.dp))
                    Text(album.name, style = MaterialTheme.typography.titleMedium)
                }
                if (open) Text("${album.tracks} tracks  ·  Album #${album.id}",
                    Modifier.padding(top = 12.dp), color = mint)
            }
        }
    }
}

private class SeatSelection(val available: Set<String>, requested: Set<String>) {
    val selected = requested intersect available
    val state = when {
        selected.isEmpty() -> ToggleableState.Off
        selected == available -> ToggleableState.On
        else -> ToggleableState.Indeterminate
    }

    fun toggleAll(): Set<String> =
        if (state == ToggleableState.On) emptySet() else available

    fun toggle(id: String): Set<String> = when (id) {
        !in available -> selected
        in selected -> selected - id
        else -> selected + id
    }
}

@Composable
private fun SeatStudy(capture: Boolean) {
    val seats = listOf("C1", "C2", "C3", "C4")
    val available = seats.toSet() - "C3"
    var picked by remember { mutableStateOf(emptySet<String>()) }
    val selection = SeatSelection(available, picked)
    val colors = CheckboxDefaults.colors(checkedColor = mint, uncheckedColor = Color(0xFFCBD5EE),
        checkmarkColor = navy, disabledUncheckedColor = Color(0xFF939DB8))

    LaunchedEffect(capture) {
        if (!capture) return@LaunchedEffect
        repeat(14) {
            for (action in listOf("C1", "all", "C2", "all", "all")) {
                val current = SeatSelection(available, picked)
                picked = if (action == "all") current.toggleAll() else current.toggle(action)
                delay(2000)
            }
        }
    }
    Column(Modifier.verticalScroll(rememberScrollState()),
        verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Column(Modifier.fillMaxWidth().background(Color(0xFF242A51), RoundedCornerShape(22.dp))
            .padding(20.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Text("MIDNIGHT CINEMA    /    ROW C", style = MaterialTheme.typography.labelLarge, color = mint)
            Text("${selection.selected.size} of ${available.size} selected", style = MaterialTheme.typography.headlineMedium)
            Row(Modifier.fillMaxWidth().clearAndSetSemantics { },
                horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                for (id in seats) {
                    val fill = when (id) {
                        !in available -> Color(0xFFFFB99D)
                        in selection.selected -> mint
                        else -> Color(0xFF414A72)
                    }
                    Box(Modifier.weight(1f).height(52.dp)
                        .background(fill, RoundedCornerShape(16.dp, 16.dp, 6.dp, 6.dp)),
                        contentAlignment = Alignment.Center) {
                        Text(id, color = if (fill == mint || id !in available) navy else Color.White)
                    }
                }
            }
        }
        Row(Modifier.fillMaxWidth().background(Color(0xFF18243A), RoundedCornerShape(16.dp))
            .triStateToggleable(state = selection.state, enabled = available.isNotEmpty(),
                role = Role.Checkbox, onClick = { picked = selection.toggleAll() })
            .heightIn(min = 62.dp).padding(horizontal = 16.dp),
            verticalAlignment = Alignment.CenterVertically) {
            TriStateCheckbox(state = selection.state, onClick = null,
                enabled = available.isNotEmpty(), colors = colors)
            Spacer(Modifier.width(14.dp))
            Text("Select all available", style = MaterialTheme.typography.titleMedium)
        }
        for (id in seats) {
            val enabled = id in available
            val checked = id in selection.selected
            Row(Modifier.fillMaxWidth().toggleable(value = checked, enabled = enabled,
                role = Role.Checkbox, onValueChange = { picked = selection.toggle(id) })
                .heightIn(min = 48.dp).padding(horizontal = 16.dp),
                verticalAlignment = Alignment.CenterVertically) {
                Checkbox(checked = checked, onCheckedChange = null, enabled = enabled, colors = colors)
                Spacer(Modifier.width(14.dp))
                Text("Seat $id", Modifier.weight(1f))
                Text(when {
                    !enabled -> "Sold out"
                    checked -> "Selected"
                    else -> "Available"
                }, color = if (!enabled) Color(0xFFFFB99D) else if (checked) mint else Color(0xFFBCC6DF))
            }
        }
        Text("C3 is sold out. Only the three available seats count toward Select all.",
            color = Color(0xFFBCC6DF), style = MaterialTheme.typography.bodyMedium)
    }
}

private class ImportProgress(done: Int, val total: Int) {
    val count = done.coerceIn(0, total.coerceAtLeast(0))
    val late = if (total > 0) (count / total).toFloat() else null
    val fraction = if (total > 0) count.toFloat() / total else null
}

@Composable
private fun ImportStudy(capture: Boolean) {
    var done by rememberSaveable { mutableIntStateOf(3) }
    var total by rememberSaveable { mutableIntStateOf(5) }
    val batch = ImportProgress(done, total)
    LaunchedEffect(capture) {
        if (!capture) return@LaunchedEffect
        repeat(14) {
            for (step in listOf(1, 3, 4, 5)) {
                done = step
                delay(2000)
            }
        }
    }
    Column(Modifier.verticalScroll(rememberScrollState()),
        verticalArrangement = Arrangement.spacedBy(16.dp)) {
        Text("PHOTO IMPORT   /   SIMULATION", style = MaterialTheme.typography.labelLarge, color = mint)
        if (batch.fraction == null || batch.late == null) {
            Text("No files queued", style = MaterialTheme.typography.headlineSmall)
            Text("Load five sample files to compare the two calculations.")
        } else {
            Text("${batch.count} of ${batch.total} files imported", style = MaterialTheme.typography.headlineSmall)
            Row(Modifier.fillMaxWidth().clearAndSetSemantics { },
                horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                repeat(total) { index ->
                    val loaded = index < batch.count
                    Box(Modifier.weight(1f).height(46.dp)
                        .background(if (loaded) mint else Color(0xFF283553), RoundedCornerShape(12.dp)),
                        contentAlignment = Alignment.Center) {
                        Text("0${index + 1}", color = if (loaded) navy else Color.White)
                    }
                }
            }
            ImportMeter("Convert after division", "(done / total).toFloat()", batch.late, Color(0xFFFFB586))
            ImportMeter("Convert before division", "done.toFloat() / total", batch.fraction, mint)
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                OutlinedButton({ done-- }, enabled = done > 0, modifier = Modifier.weight(1f)) {
                    Text("Undo", color = if (done > 0) mint else Color.Gray)
                }
                Button({ done++ }, enabled = done < total, modifier = Modifier.weight(1f),
                    colors = ButtonDefaults.buttonColors(containerColor = mint, contentColor = navy)) {
                    Text("Next file")
                }
            }
        }
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            TextButton({ total = 5; done = 0 }) {
                Text(if (total == 0) "Load five files" else "Reset", color = mint)
            }
            if (total > 0) {
                TextButton({ total = 0; done = 0 }) { Text("Empty queue", color = mint) }
            }
        }
    }
}

@Composable
private fun ImportMeter(label: String, code: String, value: Float, tint: Color) {
    Column(Modifier.fillMaxWidth().background(Color(0xFF192540), RoundedCornerShape(18.dp))
        .padding(16.dp), verticalArrangement = Arrangement.spacedBy(9.dp)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(label, Modifier.weight(1f), style = MaterialTheme.typography.titleMedium)
            Text("${Math.round(100 * value)}%", color = tint, style = MaterialTheme.typography.headlineSmall)
        }
        LinearProgressIndicator(progress = { value }, modifier = Modifier.fillMaxWidth().height(10.dp)
            .semantics { contentDescription = label }, color = tint, trackColor = Color(0xFF41506C))
        Text(code, color = Color(0xFFE5ECFF), fontFamily = androidx.compose.ui.text.font.FontFamily.Monospace,
            style = MaterialTheme.typography.bodyMedium)
    }
}

private data class TrackSample(val label: String, val title: String, val duration: String)

private val trackSamples = listOf(
    TrackSample("Short", "Dawn", "4:08"),
    TrackSample("Long", "Between the Lighthouse and the Last Morning Ferry", "4:08"),
    TrackSample("File", "untitled_session_side_b_take_047_remastered.wav", "1:12:36")
)

@Composable
private fun TrackWidthStudy(capture: Boolean) {
    var selected by rememberSaveable { mutableIntStateOf(1) }
    val sample = trackSamples[selected]
    LaunchedEffect(capture) {
        if (!capture) return@LaunchedEffect
        repeat(24) {
            for (index in listOf(1, 0, 2, 0)) {
                selected = index
                delay(2000)
            }
        }
    }
    Column(Modifier.verticalScroll(rememberScrollState()),
        verticalArrangement = Arrangement.spacedBy(15.dp)) {
        Text("QUEUE   /   SAMPLE TRACK", color = mint, style = MaterialTheme.typography.labelLarge)
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            trackSamples.forEachIndexed { index, item ->
                FilterChip(selected = selected == index, onClick = { selected = index },
                    label = { Text(item.label) },
                    colors = FilterChipDefaults.filterChipColors(
                        labelColor = Color.White, selectedLabelColor = navy, selectedContainerColor = mint
                    ))
            }
        }
        Text(sample.title, style = MaterialTheme.typography.titleMedium)
        Text("Duration   " + sample.duration, color = mint, style = MaterialTheme.typography.titleSmall)
        TrackWidthCard(sample, selected, weighted = false)
        TrackWidthCard(sample, selected, weighted = true)
        Text("Both titles use one line and an ellipsis. The second row measures the time before giving the title its space.",
            style = MaterialTheme.typography.bodyMedium, color = Color(0xFFBECDE5))
    }
}

@Composable
private fun TrackWidthCard(track: TrackSample, cover: Int, weighted: Boolean) {
    val accent = if (weighted) mint else Color(0xFFFFBD89)
    Column(Modifier.fillMaxWidth().background(Color(0xFF1A2944), RoundedCornerShape(18.dp))
        .padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Text(if (weighted) "02   /   Weighted title" else "01   /   No weight",
            color = accent, style = MaterialTheme.typography.titleMedium)
        Row(Modifier.fillMaxWidth().semantics(mergeDescendants = true) {},
            horizontalArrangement = Arrangement.spacedBy(10.dp),
            verticalAlignment = Alignment.CenterVertically) {
            Cover(cover, Modifier.size(48.dp))
            Text(track.title, modifier = if (weighted) Modifier.weight(1f) else Modifier,
                maxLines = 1, overflow = TextOverflow.Ellipsis,
                style = MaterialTheme.typography.bodyLarge)
            Text(track.duration, maxLines = 1, color = accent,
                style = MaterialTheme.typography.titleMedium)
        }
        Text(if (weighted) "Modifier.weight(1f)" else "Modifier",
            fontFamily = androidx.compose.ui.text.font.FontFamily.Monospace,
            color = Color(0xFFD5E2F8), style = MaterialTheme.typography.bodyMedium)
    }
}
