package dev.example.smoke;

import android.app.Activity;
import android.os.Bundle;
import android.view.Gravity;
import android.widget.Button;
import android.widget.FrameLayout;

public final class MainActivity extends Activity {
    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        Button button = new Button(this);
        button.setAllCaps(false);
        button.setText("Continue");
        button.setOnClickListener(view -> button.setText("Success"));
        setContentView(button, new FrameLayout.LayoutParams(-2, -2, Gravity.CENTER));
    }
}
