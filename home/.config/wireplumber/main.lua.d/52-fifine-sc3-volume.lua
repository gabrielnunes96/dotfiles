-- Mesa fifine SC3: o volume de hardware informa uma faixa de dB errada
-- (0 a +16 dB). Nos perfis analógico/digital o PipeWire grava 0 no
-- "PCM Playback Volume" com o volume do sistema abaixo de ~50%, e a saída
-- fica muda (soft-mixer e ignore-dB não impediram isso no PipeWire 1.0.5).
-- O perfil Pro Audio não usa o mixer da placa: o hardware fica no máximo
-- e o volume do sistema é aplicado por software.
-- O perfil escolhido no ícone de som fica salvo e passa por cima desta regra,
-- então a placa usa um conjunto de perfis vazio (fifine-sc3-pro-only.conf, em
-- ~/.config/alsa-card-profile/mixer/profile-sets/): só existe Pro Audio.
-- Arquivo separado de 51-audio-devices.lua, que é gerado pelo audio-devices.

table.insert(alsa_monitor.rules, {
  matches = { { { "device.name", "equals", "alsa_card.usb-MV-SILICON_fifine_SC3_20190808-00" } } },
  apply_properties = {
    ["device.profile"] = "pro-audio",
    ["device.profile-set"] = "fifine-sc3-pro-only.conf",
  },
})

-- No Pro Audio os canais viram aux0/aux1, e apps baseados em navegador
-- (Claude, Discord, Firefox) não reconhecem o microfone. Mapeia como estéreo.
table.insert(alsa_monitor.rules, {
  matches = { { { "node.name", "matches", "alsa_*.usb-MV-SILICON_fifine_SC3_20190808-00.pro-*" } } },
  apply_properties = {
    ["audio.position"] = "FL,FR",
  },
})
