package com.winlator;

import android.Manifest;
import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.content.res.Configuration;
import android.net.Uri;
import android.os.Bundle;
import android.view.MenuItem;
import android.widget.Toast;

import androidx.annotation.IntRange;
import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.appcompat.app.ActionBar;
import androidx.appcompat.app.AppCompatActivity;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;
import androidx.core.view.GravityCompat;
import androidx.drawerlayout.widget.DrawerLayout;
import androidx.fragment.app.Fragment;
import androidx.fragment.app.FragmentManager;
import androidx.preference.PreferenceManager;

import com.google.android.material.navigation.NavigationView;
import com.winlator.contentdialog.AboutDialog;
import com.winlator.core.AppUtils;
import com.winlator.core.Callback;
import com.winlator.core.LocaleHelper;
import com.winlator.core.PreloaderDialog;
import com.winlator.xenvironment.RootFSInstaller;

import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.Locale;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.zip.ZipEntry;
import java.util.zip.ZipInputStream;

public class MainActivity extends AppCompatActivity implements NavigationView.OnNavigationItemSelectedListener {
    public static final boolean DEBUG_MODE = false; // FIXME change to false
    public static final @IntRange(from = 1, to = 19) byte CONTAINER_PATTERN_COMPRESSION_LEVEL = 9;
    public static final byte PERMISSION_WRITE_EXTERNAL_STORAGE_REQUEST_CODE = 1;
    public static final byte OPEN_FILE_REQUEST_CODE = 2;
    public static final byte EDIT_INPUT_CONTROLS_REQUEST_CODE = 3;
    public static final byte OPEN_DIRECTORY_REQUEST_CODE = 4;
    public static final byte IMPORT_DRIVER_ZIP_REQUEST_CODE = 5;

    private static final String VULKAN_DRIVERS_DIR = "vulkan_drivers";
    private static final int BUFFER_SIZE = 8192;

    private DrawerLayout drawerLayout;
    public final PreloaderDialog preloaderDialog = new PreloaderDialog(this);
    private final ExecutorService ioExecutor = Executors.newSingleThreadExecutor();

    private boolean editInputControls = false;
    private int selectedProfileId;
    private Callback<Uri> openFileCallback;
    private Callback<File> importDriverCallback;
    private SharedPreferences preferences;
    private Fragment currentFragment;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        AppUtils.setActivityTheme(this);
        super.onCreate(savedInstanceState);
        setContentView(R.layout.main_activity);

        drawerLayout = findViewById(R.id.DrawerLayout);
        NavigationView navigationView = findViewById(R.id.NavigationView);
        navigationView.setNavigationItemSelectedListener(this);

        setSupportActionBar(findViewById(R.id.Toolbar));
        ActionBar actionBar = getSupportActionBar();
        if (actionBar != null) {
            actionBar.setDisplayHomeAsUpEnabled(true);
        }

        preferences = PreferenceManager.getDefaultSharedPreferences(this);

        Intent intent = getIntent();
        editInputControls = intent.getBooleanExtra("edit_input_controls", false);
        if (editInputControls) {
            selectedProfileId = intent.getIntExtra("selected_profile_id", 0);
            if (actionBar != null) {
                actionBar.setHomeAsUpIndicator(R.drawable.icon_action_bar_back);
            }
            onNavigationItemSelected(navigationView.getMenu().findItem(R.id.menu_item_input_controls));
            navigationView.setCheckedItem(R.id.menu_item_input_controls);
        }
        else {
            boolean showShortcutsFirst = preferences.getBoolean("show_shortcuts_first", false);
            int selectedMenuItemId = intent.getIntExtra("selected_menu_item_id", 0);
            int menuItemId = selectedMenuItemId > 0
                ? selectedMenuItemId
                : (showShortcutsFirst ? R.id.menu_item_shortcuts : R.id.menu_item_containers);

            if (actionBar != null) {
                actionBar.setHomeAsUpIndicator(R.drawable.icon_action_bar_menu);
            }
            onNavigationItemSelected(navigationView.getMenu().findItem(menuItemId));
            navigationView.setCheckedItem(menuItemId);
            if (!requestAppPermissions()) RootFSInstaller.installIfNeeded(this);

            int containerId = intent.getIntExtra("container_id", 0);
            String startPath = intent.getStringExtra("start_path");
            if (containerId > 0 && startPath != null) {
                showFragment(new ContainerFileManagerFragment(containerId, startPath));
            }
        }
    }

    @Override
    protected void attachBaseContext(Context newBase) {
        super.attachBaseContext(LocaleHelper.setSystemLocale(newBase));
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        ioExecutor.shutdownNow();
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, @NonNull String[] permissions, @NonNull int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode == PERMISSION_WRITE_EXTERNAL_STORAGE_REQUEST_CODE) {
            if (grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                RootFSInstaller.installIfNeeded(this);
            }
            else finish();
        }
    }

    @Override
    public void onActivityResult(int requestCode, int resultCode, @Nullable Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (resultCode != Activity.RESULT_OK || data == null || data.getData() == null) return;

        Uri uri = data.getData();
        if (requestCode == OPEN_FILE_REQUEST_CODE) {
            if (openFileCallback != null) {
                openFileCallback.call(uri);
                openFileCallback = null;
            }
        }
        else if (requestCode == IMPORT_DRIVER_ZIP_REQUEST_CODE) {
            importVulkanDriverZip(uri);
        }
    }

    @Override
    public void onConfigurationChanged(@NonNull Configuration newConfig) {
        super.onConfigurationChanged(newConfig);
        if ((newConfig.orientation == Configuration.ORIENTATION_LANDSCAPE ||
            newConfig.orientation == Configuration.ORIENTATION_PORTRAIT) && currentFragment instanceof BaseFileManagerFragment) {
            ((BaseFileManagerFragment)currentFragment).onOrientationChanged();
        }
    }

    @Override
    public void onBackPressed() {
        if (currentFragment != null && currentFragment.isVisible()) {
            if (currentFragment instanceof BaseFileManagerFragment) {
                BaseFileManagerFragment fileManagerFragment = (BaseFileManagerFragment)currentFragment;
                if (fileManagerFragment.onBackPressed()) return;
            }
            else if (currentFragment instanceof ContainersFragment) {
                finish();
            }
        }

        showFragment(new ContainersFragment());
    }

    public void setOpenFileCallback(Callback<Uri> openFileCallback) {
        this.openFileCallback = openFileCallback;
    }

    public void setImportDriverCallback(Callback<File> importDriverCallback) {
        this.importDriverCallback = importDriverCallback;
    }

    /**
     * Abre o seletor de arquivos para escolher um pacote .zip de driver Vulkan (ex.: PanVK).
     */
    public void launchDriverZipPicker() {
        Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT);
        intent.addCategory(Intent.CATEGORY_OPENABLE);
        intent.setType("application/zip");
        intent.putExtra(Intent.EXTRA_MIME_TYPES, new String[]{"application/zip", "application/x-zip-compressed", "application/octet-stream"});
        startActivityForResult(Intent.createChooser(intent, getString(R.string.select_driver_zip)), IMPORT_DRIVER_ZIP_REQUEST_CODE);
    }

    /**
     * Valida e extrai um ZIP de driver PanVK para o diretório interno de drivers Vulkan.
     */
    public void importVulkanDriverZip(@NonNull Uri zipUri) {
        preloaderDialog.show(R.string.installing_driver);

        ioExecutor.execute(() -> {
            File tempExtractDir = null;
            try {
                File baseDriversDir = new File(getFilesDir(), VULKAN_DRIVERS_DIR);
                if (!baseDriversDir.exists() && !baseDriversDir.mkdirs()) {
                    throw new IOException("Falha ao criar diretório de drivers.");
                }

                String folderName = "panvk_" + System.currentTimeMillis();
                tempExtractDir = new File(baseDriversDir, folderName);
                if (!tempExtractDir.mkdirs()) {
                    throw new IOException("Falha ao criar pasta de destino do driver.");
                }

                boolean foundVulkanLibrary = false;
                boolean looksLikePanVkOrMeta = false;

                try (InputStream rawIn = getContentResolver().openInputStream(zipUri)) {
                    if (rawIn == null) {
                        throw new IOException("Não foi possível abrir o arquivo ZIP selecionado.");
                    }

                    try (ZipInputStream zis = new ZipInputStream(new BufferedInputStream(rawIn))) {
                        ZipEntry entry;
                        while ((entry = zis.getNextEntry()) != null) {
                            String entryName = entry.getName();
                            File outFile = resolveSafeZipEntry(tempExtractDir, entryName);

                            if (entry.isDirectory()) {
                                if (!outFile.exists() && !outFile.mkdirs()) {
                                    throw new IOException("Falha ao criar subdiretório: " + entryName);
                                }
                            }
                            else {
                                File parent = outFile.getParentFile();
                                if (parent != null && !parent.exists() && !parent.mkdirs()) {
                                    throw new IOException("Falha ao criar pasta pai: " + entryName);
                                }

                                writeZipEntryToFile(zis, outFile);

                                String lowerName = outFile.getName().toLowerCase(Locale.ROOT);
                                if (lowerName.endsWith(".so") && (lowerName.contains("vulkan") || lowerName.contains("panvk"))) {
                                    foundVulkanLibrary = true;
                                }
                                if (lowerName.contains("panvk") || lowerName.equals("meta.json") || lowerName.endsWith(".json")) {
                                    looksLikePanVkOrMeta = true;
                                }
                            }
                            zis.closeEntry();
                        }
                    }
                }

                if (!foundVulkanLibrary) {
                    throw new IOException("O ZIP não contém uma biblioteca Vulkan (.so) válida.");
                }

                // Se o ZIP tiver apenas uma subpasta raiz, promove o conteúdo para tempExtractDir
                flattenSingleRootDirectoryIfNeeded(tempExtractDir);

                // Opcional: persiste o driver ativo nas preferências (ajuste conforme o gerenciador do seu fork)
                preferences.edit()
                    .putString("selected_vulkan_driver", "panvk")
                    .putString("custom_vulkan_driver_path", tempExtractDir.getAbsolutePath())
                    .apply();

                final File installedDriverDir = tempExtractDir;
                final boolean warningMissingPanVkTag = !looksLikePanVkOrMeta;

                runOnUiThread(() -> {
                    preloaderDialog.dismiss();
                    String msg = warningMissingPanVkTag
                        ? "Driver Vulkan importado (verifique se o pacote é compatível com PanVK)."
                        : "Driver PanVK importado com sucesso.";
                    Toast.makeText(MainActivity.this, msg, Toast.LENGTH_LONG).show();

                    if (importDriverCallback != null) {
                        importDriverCallback.call(installedDriverDir);
                    }
                });
            }
            catch (Exception e) {
                deleteRecursively(tempExtractDir);
                final String errorMessage = e.getMessage() != null ? e.getMessage() : "Erro ao importar ZIP do driver.";
                runOnUiThread(() -> {
                    preloaderDialog.dismiss();
                    Toast.makeText(MainActivity.this, errorMessage, Toast.LENGTH_LONG).show();
                });
            }
        });
    }

    /**
     * Impede ataques de Zip Slip garantindo que o caminho canônico fique dentro de targetDir.
     */
    private static File resolveSafeZipEntry(@NonNull File targetDir, @NonNull String entryName) throws IOException {
        File targetFile = new File(targetDir, entryName);
        String targetDirPath = targetDir.getCanonicalPath() + File.separator;
        String resolvedPath = targetFile.getCanonicalPath();
        if (!resolvedPath.startsWith(targetDirPath) && !resolvedPath.equals(targetDir.getCanonicalPath())) {
            throw new IOException("Entrada ZIP inválida detectada: " + entryName);
        }
        return targetFile;
    }

    private static void writeZipEntryToFile(@NonNull ZipInputStream zis, @NonNull File outFile) throws IOException {
        byte[] buffer = new byte[BUFFER_SIZE];
        try (BufferedOutputStream bos = new BufferedOutputStream(new FileOutputStream(outFile))) {
            int bytesRead;
            while ((bytesRead = zis.read(buffer)) != -1) {
                bos.write(buffer, 0, bytesRead);
            }
            bos.flush();
        }
    }

    private static void flattenSingleRootDirectoryIfNeeded(@NonNull File dir) {
        File[] children = dir.listFiles();
        if (children != null && children.length == 1 && children[0].isDirectory()) {
            File singleSubdir = children[0];
            File[] innerFiles = singleSubdir.listFiles();
            if (innerFiles != null) {
                for (File child : innerFiles) {
                    File dest = new File(dir, child.getName());
                    if (!child.renameTo(dest)) {
                        // Fallback caso renameTo não mova entre caminhos
                        copyRecursively(child, dest);
                        deleteRecursively(child);
                    }
                }
            }
            deleteRecursively(singleSubdir);
        }
    }

    private static void copyRecursively(@NonNull File src, @NonNull File dst) {
        if (src.isDirectory()) {
            if (!dst.exists() && !dst.mkdirs()) return;
            File[] files = src.listFiles();
            if (files != null) {
                for (File f : files) {
                    copyRecursively(f, new File(dst, f.getName()));
                }
            }
        }
        else {
            try (InputStream in = new java.io.FileInputStream(src);
                 BufferedOutputStream out = new BufferedOutputStream(new FileOutputStream(dst))) {
                byte[] buf = new byte[BUFFER_SIZE];
                int len;
                while ((len = in.read(buf)) > 0) {
                    out.write(buf, 0, len);
                }
                out.flush();
            }
            catch (IOException ignored) {
            }
        }
    }

    private static void deleteRecursively(@Nullable File target) {
        if (target == null || !target.exists()) return;
        if (target.isDirectory()) {
            File[] files = target.listFiles();
            if (files != null) {
                for (File child : files) {
                    deleteRecursively(child);
                }
            }
        }
        //noinspection ResultOfMethodCallIgnored
        target.delete();
    }

    private boolean requestAppPermissions() {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.WRITE_EXTERNAL_STORAGE) == PackageManager.PERMISSION_GRANTED &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.READ_EXTERNAL_STORAGE) == PackageManager.PERMISSION_GRANTED) return false;

        String[] permissions = new String[]{Manifest.permission.WRITE_EXTERNAL_STORAGE, Manifest.permission.READ_EXTERNAL_STORAGE};
        ActivityCompat.requestPermissions(this, permissions, PERMISSION_WRITE_EXTERNAL_STORAGE_REQUEST_CODE);
        return true;
    }

    @Override
    public boolean onOptionsItemSelected(MenuItem menuItem) {
        int itemId = menuItem.getItemId();
        if (itemId == R.id.menu_item_add ||
            itemId == R.id.menu_item_home ||
            itemId == R.id.menu_item_view_style ||
            itemId == R.id.menu_item_new_folder) {
            return super.onOptionsItemSelected(menuItem);
        }
        else {
            if (editInputControls) {
                setResult(RESULT_OK);
                finish();
            }
            else {
                if (currentFragment instanceof BaseFileManagerFragment) {
                    BaseFileManagerFragment fileManagerFragment = (BaseFileManagerFragment)currentFragment;
                    if (fileManagerFragment.onOptionsMenuClicked()) return true;
                }
                drawerLayout.openDrawer(GravityCompat.START);
            }
            return true;
        }
    }

    @Override
    public boolean onNavigationItemSelected(@NonNull MenuItem item) {
        FragmentManager fragmentManager = getSupportFragmentManager();
        if (fragmentManager.getBackStackEntryCount() > 0) {
            fragmentManager.popBackStack(null, FragmentManager.POP_BACK_STACK_INCLUSIVE);
        }

        switch (item.getItemId()) {
            case R.id.menu_item_shortcuts:
                preferences.edit().putBoolean("show_shortcuts_first", true).apply();
                showFragment(new ShortcutsFragment());
                break;
            case R.id.menu_item_containers:
                preferences.edit().putBoolean("show_shortcuts_first", false).apply();
                showFragment(new ContainersFragment());
                break;
            case R.id.menu_item_input_controls:
                showFragment(new InputControlsFragment(selectedProfileId));
                break;
            case R.id.menu_item_settings:
                showFragment(new SettingsFragment());
                break;
            case R.id.menu_item_about:
                (new AboutDialog(this)).show();
                break;
        }
        return true;
    }

    public void showFragment(Fragment fragment) {
        FragmentManager fragmentManager = getSupportFragmentManager();
        fragmentManager.beginTransaction()
            .replace(R.id.FLFragmentContainer, fragment)
            .commit();

        drawerLayout.closeDrawer(GravityCompat.START);
        currentFragment = fragment;
    }
}
