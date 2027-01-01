package com.markys.encantics.share;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;

import androidx.core.content.FileProvider;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.UsedByGodot;

import java.io.File;

/**
 * Folha nativa de compartilhamento (ACTION_SEND) do Encantics.
 *
 * O jogo chama shareFile() somente depois do toque explicito em
 * "Compartilhar" e da confirmacao com previa. O arquivo (cartao PNG ou
 * audio WAV do Eco) ja esta salvo em user://compartilhar/ pelo
 * scripts/share_bridge.gd; aqui ele vira um content:// via FileProvider
 * (file:// e proibido no Android moderno) e a pessoa escolhe o
 * aplicativo de destino na folha do sistema. Nada e enviado por rede
 * por este plugin.
 */
public class EncanticsSharePlugin extends GodotPlugin {

    public EncanticsSharePlugin(Godot godot) {
        super(godot);
    }

    @Override
    public String getPluginName() {
        return "EncanticsShare";
    }

    /**
     * @param absolutePath caminho absoluto do arquivo salvo pelo jogo
     * @param mimeType     "image/png" ou "audio/wav"
     * @param text         legenda generica (sem nome nem dado da crianca)
     * @param title        titulo da folha do sistema
     * @return true se a folha foi aberta
     */
    @UsedByGodot
    public boolean shareFile(final String absolutePath, final String mimeType,
                             final String text, final String title) {
        final Activity activity = getActivity();
        if (activity == null || absolutePath == null) {
            return false;
        }
        final File file = new File(absolutePath);
        if (!file.isFile()) {
            return false;
        }
        final Uri uri;
        try {
            String authority = activity.getPackageName() + ".encanticsshare.fileprovider";
            uri = FileProvider.getUriForFile(activity, authority, file);
        } catch (IllegalArgumentException e) {
            // Arquivo fora das pastas declaradas em encantics_share_paths.xml.
            return false;
        }
        activity.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                Intent send = new Intent(Intent.ACTION_SEND);
                send.setType(mimeType == null ? "*/*" : mimeType);
                send.putExtra(Intent.EXTRA_STREAM, uri);
                if (text != null && !text.isEmpty()) {
                    send.putExtra(Intent.EXTRA_TEXT, text);
                }
                send.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
                Intent chooser = Intent.createChooser(send, title);
                chooser.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
                activity.startActivity(chooser);
            }
        });
        return true;
    }
}
