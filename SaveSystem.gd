extends Node

func _ready():
    load_save_system()

func load_save_system():
    var save_file = File.new()
    if save_file.file_exists("user://save_system.tres"):
        save_file.open("user://save_system.tres", File.READ)
        var save_system = save_file.get_as_typed_array()
        save_file.close()
        # Burada save_system'ı kullanarak oyunun kaydedilmesini ve yüklü olması gerekiyor
    else:
        # Başlangıçta kaydedilmemişse varsayılan ayarları yükleyin
        var default_save_system = {
            "version": 1,
            "autosave_interval": 60,
            "mid_customer_save_enabled": true
        }
        save_save_system(default_save_system)

func save_save_system(save_system: Dictionary):
    var save_file = File.new()
    save_file.open("user://save_system.tres", File.WRITE)
    save_file.store_var(save_system)
    save_file.close()

func get_save_system():
    var save_file = File.new()
    if save_file.file_exists("user://save_system.tres"):
        save_file.open("user://save_system.tres", File.READ)
        var save_system = save_file.get_as_typed_array()
        save_file.close()
        return save_system
    else:
        return null
