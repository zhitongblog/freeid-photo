package com.freeidphoto.app

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.compose.setContent
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.annotation.OptIn
import androidx.camera.core.CameraSelector
import androidx.camera.core.ExperimentalGetImage
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageCapture
import androidx.camera.core.ImageCaptureException
import androidx.camera.core.ImageProxy
import androidx.camera.core.Preview
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Cameraswitch
import androidx.compose.material.icons.filled.PhotoLibrary
import androidx.compose.material.icons.filled.Public
import androidx.compose.material3.Button
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.viewinterop.AndroidView
import androidx.core.content.ContextCompat
import androidx.lifecycle.compose.LocalLifecycleOwner
import com.freeidphoto.app.core.ComplianceSummary
import com.freeidphoto.app.core.DigitalEditPolicy
import com.freeidphoto.app.core.FaceMetrics
import com.freeidphoto.app.core.PhotoSpec
import com.freeidphoto.app.core.SpecValidator
import com.freeidphoto.app.ui.AboutSheet
import com.freeidphoto.app.ui.BatchExportSheet
import com.freeidphoto.app.ui.PrintSheetSheet
import com.freeidphoto.app.ui.SpecPickerSheet
import com.freeidphoto.app.ui.SupportSheet
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.face.FaceDetection
import com.google.mlkit.vision.face.FaceDetectorOptions
import java.util.concurrent.Executors
import kotlin.math.abs
import kotlin.math.max

class MainActivity : ComponentActivity() {
    private lateinit var supporterStore: SupporterStore

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        supporterStore = SupporterStore(applicationContext)
        val specs = (application as FreeIDApplication).specLibrary.specs

        setContent {
            MaterialTheme {
                FreeIDRoot(specs = specs, supporterStore = supporterStore)
            }
        }
    }
}

@kotlin.OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun FreeIDRoot(specs: List<PhotoSpec>, supporterStore: SupporterStore) {
    val context = LocalContext.current
    val supporterRecord by supporterStore.record.collectAsState()
    val isZh = BrandLang.current == BrandLang.ZH || BrandLang.current == BrandLang.ZH_TW

    var selectedSpec by remember {
        mutableStateOf(specs.firstOrNull { it.id == if (isZh) "cn-1inch" else "us-passport" } ?: specs.first())
    }
    var capturedBitmap by remember { mutableStateOf<Bitmap?>(null) }
    var showingSpecPicker by remember { mutableStateOf(false) }
    var showingAbout by remember { mutableStateOf(false) }
    var showingSupport by remember { mutableStateOf(false) }
    var assistMode by remember { mutableStateOf(false) }

    var hasCameraPermission by remember {
        mutableStateOf(
            ContextCompat.checkSelfPermission(context, Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED,
        )
    }
    val permissionLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestPermission(),
    ) { granted -> hasCameraPermission = granted }

    val photoPicker = rememberLauncherForActivityResult(
        ActivityResultContracts.PickVisualMedia(),
    ) { uri ->
        if (uri != null) {
            context.contentResolver.openInputStream(uri)?.use { stream ->
                val bmp = BitmapFactory.decodeStream(stream)
                if (bmp != null) capturedBitmap = bmp
            }
        }
    }

    val currentResult = capturedBitmap
    if (currentResult != null) {
        ResultScreenView(
            source = currentResult,
            spec = selectedSpec,
            allSpecs = specs,
            supporterStore = supporterStore,
            onBack = { capturedBitmap = null },
            onOpenSupport = { showingSupport = true },
        )
    } else {
        Scaffold(
            containerColor = Color.Black,
            topBar = {
                TopAppBar(
                    colors = TopAppBarDefaults.topAppBarColors(
                        containerColor = Color.Black.copy(alpha = 0.55f),
                        titleContentColor = Color.White,
                    ),
                    navigationIcon = {
                        Box(
                            modifier = Modifier
                                .padding(start = 10.dp)
                                .clip(CircleShape)
                                .background(Color.White.copy(alpha = 0.16f))
                                .clickable { showingAbout = true }
                                .padding(horizontal = 10.dp, vertical = 6.dp),
                        ) {
                            Text(
                                if (supporterRecord.isSupporter) "doaipm. ✨" else "doaipm.",
                                color = Color.White,
                                fontSize = 14.sp,
                                fontWeight = FontWeight.ExtraBold,
                            )
                        }
                    },
                    title = { Text("FreeID Photo", fontSize = 16.sp, fontWeight = FontWeight.SemiBold) },
                    actions = {
                        TextButton(onClick = { showingSpecPicker = true }) {
                            Icon(Icons.Default.Public, contentDescription = null, tint = Color.White)
                            Spacer(Modifier.size(4.dp))
                            Text(selectedSpec.displayName.text(isZh), color = Color.White, maxLines = 1)
                        }
                    },
                )
            },
        ) { innerPadding ->
            Box(modifier = Modifier.fillMaxSize().padding(innerPadding)) {
                if (hasCameraPermission) {
                    CameraCapturePane(
                        spec = selectedSpec,
                        assistMode = assistMode,
                        onToggleAssist = { assistMode = !assistMode },
                        onImportClick = {
                            photoPicker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly))
                        },
                        onCaptured = { capturedBitmap = it },
                    )
                } else {
                    Column(
                        modifier = Modifier.fillMaxSize().padding(24.dp),
                        verticalArrangement = Arrangement.Center,
                        horizontalAlignment = Alignment.CenterHorizontally,
                    ) {
                        Text(S.cameraPermissionTitle.t, color = Color.White, fontSize = 18.sp, fontWeight = FontWeight.SemiBold)
                        Spacer(Modifier.height(16.dp))
                        Button(onClick = { permissionLauncher.launch(Manifest.permission.CAMERA) }) {
                            Text(S.cameraPermissionAction.t)
                        }
                        Spacer(Modifier.height(10.dp))
                        OutlinedButton(onClick = {
                            photoPicker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly))
                        }) {
                            Text(S.importFromPhotos.t, color = Color.White)
                        }
                    }
                }
            }
        }
    }

    if (showingSpecPicker) {
        SpecPickerSheet(
            specs = specs,
            selected = selectedSpec,
            onSelect = { selectedSpec = it },
            onDismiss = { showingSpecPicker = false },
        )
    }
    if (showingAbout) {
        AboutSheet(
            store = supporterStore,
            onOpenSupport = {
                showingAbout = false
                showingSupport = true
            },
            onDismiss = { showingAbout = false },
        )
    }
    if (showingSupport) {
        SupportSheet(store = supporterStore, onDismiss = { showingSupport = false })
    }
}

@OptIn(ExperimentalGetImage::class)
@Composable
private fun CameraCapturePane(
    spec: PhotoSpec,
    assistMode: Boolean,
    onToggleAssist: () -> Unit,
    onImportClick: () -> Unit,
    onCaptured: (Bitmap) -> Unit,
) {
    val context = LocalContext.current
    val lifecycleOwner = LocalLifecycleOwner.current
    var lensFacing by remember { mutableIntStateOf(CameraSelector.LENS_FACING_FRONT) }
    var liveHint by remember { mutableStateOf(S.coachFindFace.t) }
    var liveReady by remember { mutableStateOf(false) }
    var tiltAlert by remember { mutableStateOf(false) }
    val imageCapture = remember { ImageCapture.Builder().build() }
    val analyzerExecutor = remember { Executors.newSingleThreadExecutor() }
    val detector = remember {
        val opts = FaceDetectorOptions.Builder()
            .setPerformanceMode(FaceDetectorOptions.PERFORMANCE_MODE_FAST)
            .setClassificationMode(FaceDetectorOptions.CLASSIFICATION_MODE_ALL)
            .build()
        FaceDetection.getClient(opts)
    }

    DisposableEffect(Unit) {
        onDispose {
            analyzerExecutor.shutdown()
            detector.close()
        }
    }

    Box(modifier = Modifier.fillMaxSize()) {
        AndroidView(
            modifier = Modifier.fillMaxSize(),
            factory = { ctx -> PreviewView(ctx) },
            update = { previewView ->
                val providerFuture = ProcessCameraProvider.getInstance(context)
                providerFuture.addListener({
                    val provider = providerFuture.get()
                    val preview = Preview.Builder().build().also {
                        it.setSurfaceProvider(previewView.surfaceProvider)
                    }
                    val analysis = ImageAnalysis.Builder()
                        .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
                        .build()
                        .also { ia ->
                            ia.setAnalyzer(analyzerExecutor) { proxy: ImageProxy ->
                                val mediaImage = proxy.image
                                if (mediaImage == null) {
                                    proxy.close()
                                    return@setAnalyzer
                                }
                                val input = InputImage.fromMediaImage(mediaImage, proxy.imageInfo.rotationDegrees)
                                detector.process(input)
                                    .addOnSuccessListener { faces ->
                                        when {
                                            faces.isEmpty() -> {
                                                liveHint = S.coachFindFace.t
                                                liveReady = false
                                                tiltAlert = false
                                            }
                                            faces.size > 1 -> {
                                                liveHint = S.coachOnePerson.t
                                                liveReady = false
                                                tiltAlert = false
                                            }
                                            else -> {
                                                val face = faces.first()
                                                val tilted = abs(face.headEulerAngleZ) > 6f || abs(face.headEulerAngleY) > 10f
                                                tiltAlert = tilted
                                                liveReady = !tilted
                                                liveHint = if (tilted) S.coachStraighten.t else S.coachReady.t
                                            }
                                        }
                                    }
                                    .addOnCompleteListener { proxy.close() }
                            }
                        }

                    val selector = CameraSelector.Builder().requireLensFacing(lensFacing).build()
                    provider.unbindAll()
                    provider.bindToLifecycle(lifecycleOwner, selector, preview, imageCapture, analysis)
                }, ContextCompat.getMainExecutor(context))
            },
        )

        // Head-and-shoulders oval guide
        Canvas(modifier = Modifier.fillMaxSize()) {
            val ovalW = size.width * 0.56f
            val ovalH = ovalW * 1.28f
            val topLeft = Offset((size.width - ovalW) / 2f, size.height * 0.18f)
            drawOval(
                color = if (liveReady) Color(0xFF34D399) else Color.White.copy(alpha = 0.85f),
                topLeft = topLeft,
                size = Size(ovalW, ovalH),
                style = Stroke(width = if (assistMode) 8f else 5f),
            )
        }

        // Top badges
        Column(
            modifier = Modifier.align(Alignment.TopCenter).padding(top = 12.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(6.dp),
        ) {
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Surface(color = Color.Black.copy(alpha = 0.55f), shape = CircleShape) {
                    Text(S.includeShoulders.t, color = Color.White, fontSize = 12.sp, modifier = Modifier.padding(horizontal = 12.dp, vertical = 6.dp))
                }
                Surface(
                    color = if (assistMode) Color(0xFFFACC15) else Color.Black.copy(alpha = 0.55f),
                    shape = CircleShape,
                    modifier = Modifier.clickable(onClick = onToggleAssist),
                ) {
                    Text(
                        S.assistModeToggle.t,
                        color = if (assistMode) Color.Black else Color.White,
                        fontSize = 12.sp,
                        fontWeight = FontWeight.SemiBold,
                        modifier = Modifier.padding(horizontal = 12.dp, vertical = 6.dp),
                    )
                }
            }
            if (spec.digitalEditPolicy == DigitalEditPolicy.STRICT) {
                Surface(color = Color(0xCC065F46), shape = CircleShape) {
                    Text(S.strictZeroAIEditsBadge.t, color = Color.White, fontSize = 11.sp, modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp))
                }
            }
            if (tiltAlert) {
                Surface(color = Color(0xE6FACC15), shape = CircleShape) {
                    Text(S.alertTilt.t, color = Color.Black, fontSize = 12.sp, fontWeight = FontWeight.SemiBold, modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp))
                }
            }
        }

        // Bottom coach + shutter controls
        Column(
            modifier = Modifier.align(Alignment.BottomCenter).padding(bottom = 28.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            Surface(
                color = if (assistMode) Color.Black.copy(alpha = 0.85f) else Color.Black.copy(alpha = 0.55f),
                shape = RoundedCornerShape(20.dp),
            ) {
                Text(
                    liveHint,
                    color = if (liveReady) Color(0xFF6EE7B7) else if (assistMode) Color(0xFFFACC15) else Color.White,
                    fontSize = if (assistMode) 22.sp else 15.sp,
                    fontWeight = if (assistMode) FontWeight.Bold else FontWeight.Medium,
                    modifier = Modifier.padding(horizontal = 16.dp, vertical = 8.dp),
                )
            }
            if (assistMode) {
                Text(S.assistModeHint.t, color = Color.White.copy(alpha = 0.8f), fontSize = 12.sp)
            }

            Row(
                modifier = Modifier.fillMaxWidth().padding(horizontal = 32.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically,
            ) {
                IconButton(
                    onClick = onImportClick,
                    modifier = Modifier.size(48.dp).clip(CircleShape).background(Color.Black.copy(alpha = 0.55f)),
                ) {
                    Icon(Icons.Default.PhotoLibrary, contentDescription = S.importFromPhotos.t, tint = Color.White)
                }

                // Shutter button
                Box(
                    modifier = Modifier
                        .size(76.dp)
                        .clip(CircleShape)
                        .background(Color.White)
                        .clickable {
                            imageCapture.takePicture(
                                ContextCompat.getMainExecutor(context),
                                object : ImageCapture.OnImageCapturedCallback() {
                                    override fun onCaptureSuccess(image: ImageProxy) {
                                        val bmp = imageProxyToBitmap(image, lensFacing == CameraSelector.LENS_FACING_FRONT)
                                        image.close()
                                        if (bmp != null) onCaptured(bmp)
                                    }

                                    override fun onError(exception: ImageCaptureException) = Unit
                                },
                            )
                        },
                    contentAlignment = Alignment.Center,
                ) {
                    Box(
                        modifier = Modifier
                            .size(64.dp)
                            .clip(CircleShape)
                            .background(if (liveReady) Color(0xFF34D399) else Color(0xFFE5E7EB)),
                    )
                }

                IconButton(
                    onClick = {
                        lensFacing = if (lensFacing == CameraSelector.LENS_FACING_FRONT) {
                            CameraSelector.LENS_FACING_BACK
                        } else CameraSelector.LENS_FACING_FRONT
                    },
                    modifier = Modifier.size(48.dp).clip(CircleShape).background(Color.Black.copy(alpha = 0.55f)),
                ) {
                    Icon(Icons.Default.Cameraswitch, contentDescription = null, tint = Color.White)
                }
            }
        }
    }
}

private fun imageProxyToBitmap(image: ImageProxy, mirror: Boolean): Bitmap? {
    val buffer = image.planes.firstOrNull()?.buffer ?: return null
    val bytes = ByteArray(buffer.remaining())
    buffer.get(bytes)
    val raw = BitmapFactory.decodeByteArray(bytes, 0, bytes.size) ?: return null
    val matrix = Matrix().apply {
        postRotate(image.imageInfo.rotationDegrees.toFloat())
        if (mirror) postScale(-1f, 1f)
    }
    return Bitmap.createBitmap(raw, 0, 0, raw.width, raw.height, matrix, true)
}

@kotlin.OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun ResultScreenView(
    source: Bitmap,
    spec: PhotoSpec,
    allSpecs: List<PhotoSpec>,
    supporterStore: SupporterStore,
    onBack: () -> Unit,
    onOpenSupport: () -> Unit,
) {
    val context = LocalContext.current
    val supporterRecord by supporterStore.record.collectAsState()
    val isZh = BrandLang.current == BrandLang.ZH || BrandLang.current == BrandLang.ZH_TW
    var maxKBOverride by remember { mutableStateOf<Int?>(null) }
    var saved by remember { mutableStateOf(false) }
    var showPrintSheet by remember { mutableStateOf(false) }
    var showBatchExport by remember { mutableStateOf(false) }

    val encoded = remember(source, spec, maxKBOverride) {
        ImageExporter.cropAndEncode(source, spec, maxKBOverride)
    }
    val previewBitmap = remember(encoded) {
        BitmapFactory.decodeByteArray(encoded, 0, encoded.size) ?: source
    }
    val kb = max(1, (encoded.size + 512) / 1024)

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(spec.displayName.text(isZh), fontSize = 16.sp, fontWeight = FontWeight.SemiBold) },
                navigationIcon = { TextButton(onClick = onBack) { Text("←") } },
            )
        },
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .verticalScroll(rememberScrollState())
                .padding(16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            Image(
                bitmap = previewBitmap.asImageBitmap(),
                contentDescription = spec.displayName.text(isZh),
                contentScale = ContentScale.Fit,
                modifier = Modifier.fillMaxWidth().height(300.dp),
            )

            Text(
                "${spec.pixelWidth}×${spec.pixelHeight}px · ${spec.dpi}dpi · ~$kb KB",
                style = MaterialTheme.typography.bodyMedium,
                fontWeight = FontWeight.Medium,
            )
            Text(
                S.specLastVerified.t.format(spec.lastVerified),
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )

            if (spec.digitalEditPolicy == DigitalEditPolicy.STRICT) {
                Surface(color = Color(0xFFD1FAE5), shape = RoundedCornerShape(12.dp), modifier = Modifier.fillMaxWidth()) {
                    Column(modifier = Modifier.padding(12.dp)) {
                        Text(S.strictZeroAIEditsBadge.t, color = Color(0xFF065F46), fontWeight = FontWeight.SemiBold, fontSize = 13.sp)
                        Text(S.strictZeroAIEditsNote.t, color = Color(0xFF047857), fontSize = 12.sp)
                    }
                }
            }

            // KB Target presets
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                Text(S.kbTargetLabel.t, style = MaterialTheme.typography.labelMedium)
                listOf(null to S.kbTargetAuto.t, 40 to "40 KB", 100 to "100 KB", 200 to "200 KB").forEach { (value, label) ->
                    FilterChip(
                        selected = maxKBOverride == value,
                        onClick = { maxKBOverride = value; saved = false },
                        label = { Text(label, fontSize = 12.sp) },
                    )
                }
            }

            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                Button(
                    onClick = {
                        saved = ImageExporter.saveJpegToGallery(context, encoded, "freeid_${spec.id}.jpg")
                    },
                    modifier = Modifier.weight(1f),
                ) {
                    Text(if (saved) S.saved.t else S.save.t)
                }
                OutlinedButton(
                    onClick = {
                        val uri = ImageExporter.writeTempFile(context, encoded, "freeid_${spec.id}.jpg")
                        val intent = Intent(Intent.ACTION_SEND).apply {
                            type = "image/jpeg"
                            putExtra(Intent.EXTRA_STREAM, uri)
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                        context.startActivity(Intent.createChooser(intent, S.share.t))
                    },
                    modifier = Modifier.weight(1f),
                ) {
                    Text(S.share.t)
                }
            }

            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                OutlinedButton(onClick = { showPrintSheet = true }, modifier = Modifier.weight(1f)) {
                    Text(S.printSheet.t)
                }
                OutlinedButton(onClick = { showBatchExport = true }, modifier = Modifier.weight(1f)) {
                    Text(S.batchExportTitle.t)
                }
            }

            TextButton(
                onClick = {
                    val report = SpecValidator.validate(
                        FaceMetrics(
                            faceCount = 1,
                            headHeightFraction = spec.headHeight.midpoint / spec.outputSize.heightMM,
                            eyeLineFromBottomFraction = spec.eyeLineFromBottom.midpoint / spec.outputSize.heightMM,
                            faceCenterXFraction = 0.5,
                            backgroundHex = spec.background.hex,
                        ),
                        spec,
                    )
                    val summary = ComplianceSummary.buildText(spec, report, encoded.size, if (isZh) "zh" else "en")
                    val intent = Intent(Intent.ACTION_SEND).apply {
                        type = "text/plain"
                        putExtra(Intent.EXTRA_TEXT, summary)
                    }
                    context.startActivity(Intent.createChooser(intent, S.complianceReportShare.t))
                },
            ) {
                Text(S.complianceReportShare.t)
            }

            Text(
                text = if (supporterRecord.isSupporter) "doaipm. · ✨ ${S.supportBadgeName.t}" else "doaipm. · ${S.resultSupportLink.t}",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                textAlign = TextAlign.Center,
                modifier = Modifier.clickable(onClick = onOpenSupport).padding(vertical = 8.dp),
            )
        }
    }

    if (showPrintSheet) {
        PrintSheetSheet(photo = previewBitmap, spec = spec, onDismiss = { showPrintSheet = false })
    }
    if (showBatchExport) {
        BatchExportSheet(source = source, allSpecs = allSpecs, currentSpec = spec, onDismiss = { showBatchExport = false })
    }
}
