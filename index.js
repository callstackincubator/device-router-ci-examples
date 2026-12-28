import { registerRootComponent } from 'expo';
import { useState } from 'react';
import { Button, Text, View } from 'react-native';

function App() {
  const [done, setDone] = useState(false);
  return (
    <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', backgroundColor: 'white' }}>
      {done ? <Text style={{ fontSize: 32, color: 'green' }}>Success</Text>
            : <Button title="Continue" onPress={() => setDone(true)} />}
    </View>
  );
}

registerRootComponent(App);
