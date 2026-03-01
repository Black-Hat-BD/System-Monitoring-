#!/usr/bin/env ruby
# ============================================================
# Advanced System Monitor - Performance Tracking Tool
# Version: 1.0
# Platform: Termux / Linux
# Description: Real-time system resource monitoring
# ============================================================

require 'json'
require 'time'

# Color codes for beautiful terminal output
class Colors
  RESET = "\e[0m"
  BOLD = "\e[1m"
  DIM = "\e[2m"
  
  # Foreground colors
  BLACK = "\e[30m"
  RED = "\e[31m"
  GREEN = "\e[32m"
  YELLOW = "\e[33m"
  BLUE = "\e[34m"
  MAGENTA = "\e[35m"
  CYAN = "\e[36m"
  WHITE = "\e[37m"
  
  # Background colors
  BG_BLACK = "\e[40m"
  BG_RED = "\e[41m"
  BG_GREEN = "\e[42m"
  BG_YELLOW = "\e[43m"
  BG_BLUE = "\e[44m"
  BG_MAGENTA = "\e[45m"
  BG_CYAN = "\e[46m"
  BG_WHITE = "\e[47m"
  
  def self.colorize(text, color)
    "#{color}#{text}#{RESET}"
  end
  
  def self.status_color(percentage)
    if percentage >= 90
      RED
    elsif percentage >= 70
      YELLOW
    elsif percentage >= 50
      CYAN
    else
      GREEN
    end
  end
end

# Progress bar generator
class ProgressBar
  def self.generate(percentage, width = 40)
    filled = (width * percentage / 100.0).round
    empty = width - filled
    
    color = Colors.status_color(percentage)
    bar = "#{Colors.colorize('█' * filled, color)}#{Colors::DIM}#{'░' * empty}#{Colors::RESET}"
    
    "#{bar} #{sprintf('%.1f', percentage)}%"
  end
end

# System Monitor Main Class
class SystemMonitor
  attr_reader :start_time
  
  def initialize
    @start_time = Time.now
    @history = {
      cpu: [],
      memory: [],
      disk: [],
      network: { sent: 0, received: 0 }
    }
  end
  
  # Clear screen
  def clear_screen
    print "\e[2J\e[H"
  end
  
  # Display banner
  def display_banner
    banner = <<-BANNER
#{Colors.colorize("╔" + "═" * 68 + "╗", Colors::CYAN)}
#{Colors.colorize("║", Colors::CYAN)}#{Colors.colorize("          ADVANCED SYSTEM MONITOR v1.0", Colors::BOLD + Colors::GREEN).center(68)}#{Colors.colorize("║", Colors::CYAN)}
#{Colors.colorize("║", Colors::CYAN)}#{Colors.colorize("      Real-Time Performance & Resource Tracking", Colors::YELLOW).center(68)}#{Colors.colorize("║", Colors::CYAN)}
#{Colors.colorize("╚" + "═" * 68 + "╝", Colors::CYAN)}
    BANNER
    puts banner
  end
  
  # Get CPU information
  def get_cpu_info
    cpu_info = {}
    
    if File.exist?('/proc/cpuinfo')
      cpuinfo = File.read('/proc/cpuinfo')
      
      # Get CPU model
      if cpuinfo =~ /model name\s*:\s*(.+)/
        cpu_info[:model] = $1.strip
      elsif cpuinfo =~ /Hardware\s*:\s*(.+)/
        cpu_info[:model] = $1.strip
      else
        cpu_info[:model] = "Unknown CPU"
      end
      
      # Count cores
      cpu_info[:cores] = cpuinfo.scan(/^processor/).count
      
      # Get CPU frequency (if available)
      if File.exist?('/sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq')
        freq = File.read('/sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq').strip.to_i
        cpu_info[:frequency] = "#{(freq / 1000.0).round} MHz"
      end
    else
      cpu_info[:model] = "Unknown"
      cpu_info[:cores] = 1
    end
    
    cpu_info
  end
  
  # Get CPU usage
  def get_cpu_usage
    if File.exist?('/proc/stat')
      # Read first line of /proc/stat
      stat1 = File.read('/proc/stat').lines.first.split
      
      sleep(0.1)
      
      stat2 = File.read('/proc/stat').lines.first.split
      
      # Calculate CPU usage
      user1, nice1, system1, idle1 = stat1[1..4].map(&:to_f)
      user2, nice2, system2, idle2 = stat2[1..4].map(&:to_f)
      
      total1 = user1 + nice1 + system1 + idle1
      total2 = user2 + nice2 + system2 + idle2
      
      total_diff = total2 - total1
      idle_diff = idle2 - idle1
      
      usage = total_diff > 0 ? ((total_diff - idle_diff) / total_diff * 100) : 0
      
      return usage.round(2)
    end
    
    0.0
  end
  
  # Get per-core CPU usage
  def get_per_core_usage
    cores = []
    
    if File.exist?('/proc/stat')
      stat_lines = File.read('/proc/stat').lines
      
      stat_lines.each_with_index do |line, index|
        if line.start_with?('cpu') && line !~ /^cpu\s/
          parts = line.split
          core_num = parts[0].gsub('cpu', '').to_i
          
          user, nice, system, idle = parts[1..4].map(&:to_f)
          total = user + nice + system + idle
          
          sleep(0.05)
          
          stat_lines2 = File.read('/proc/stat').lines
          parts2 = stat_lines2[index].split
          user2, nice2, system2, idle2 = parts2[1..4].map(&:to_f)
          total2 = user2 + nice2 + system2 + idle2
          
          total_diff = total2 - total
          idle_diff = idle2 - idle
          
          usage = total_diff > 0 ? ((total_diff - idle_diff) / total_diff * 100) : 0
          
          cores << { core: core_num, usage: usage.round(2) }
        end
      end
    end
    
    cores
  end
  
  # Get memory information
  def get_memory_info
    memory = {
      total: 0,
      free: 0,
      available: 0,
      used: 0,
      cached: 0,
      buffers: 0,
      swap_total: 0,
      swap_free: 0,
      swap_used: 0
    }
    
    if File.exist?('/proc/meminfo')
      meminfo = File.read('/proc/meminfo')
      
      meminfo.each_line do |line|
        case line
        when /^MemTotal:\s+(\d+)/
          memory[:total] = $1.to_i
        when /^MemFree:\s+(\d+)/
          memory[:free] = $1.to_i
        when /^MemAvailable:\s+(\d+)/
          memory[:available] = $1.to_i
        when /^Cached:\s+(\d+)/
          memory[:cached] = $1.to_i
        when /^Buffers:\s+(\d+)/
          memory[:buffers] = $1.to_i
        when /^SwapTotal:\s+(\d+)/
          memory[:swap_total] = $1.to_i
        when /^SwapFree:\s+(\d+)/
          memory[:swap_free] = $1.to_i
        end
      end
      
      memory[:used] = memory[:total] - memory[:free] - memory[:buffers] - memory[:cached]
      memory[:swap_used] = memory[:swap_total] - memory[:swap_free]
    end
    
    memory
  end
  
  # Format bytes to human readable
  def format_bytes(kb)
    if kb >= 1024 * 1024
      "#{(kb / (1024.0 * 1024)).round(2)} GB"
    elsif kb >= 1024
      "#{(kb / 1024.0).round(2)} MB"
    else
      "#{kb} KB"
    end
  end
  
  # Get disk usage
  def get_disk_usage
    disks = []
    
    begin
      df_output = `df -h 2>/dev/null`
      
      df_output.lines.drop(1).each do |line|
        parts = line.split
        next if parts.size < 6
        
        filesystem = parts[0]
        size = parts[1]
        used = parts[2]
        available = parts[3]
        usage_percent = parts[4].gsub('%', '').to_i
        mount = parts[5]
        
        # Filter out some special filesystems
        next if filesystem.start_with?('tmpfs', 'devtmpfs', 'overlay')
        next if mount == '/dev' || mount.start_with?('/sys', '/proc')
        
        disks << {
          filesystem: filesystem,
          size: size,
          used: used,
          available: available,
          usage: usage_percent,
          mount: mount
        }
      end
    rescue => e
      # Fallback method
      if File.exist?('/')
        disks << {
          filesystem: 'rootfs',
          size: 'N/A',
          used: 'N/A',
          available: 'N/A',
          usage: 0,
          mount: '/'
        }
      end
    end
    
    disks
  end
  
  # Get network statistics
  def get_network_stats
    networks = []
    
    if File.exist?('/proc/net/dev')
      net_dev = File.read('/proc/net/dev').lines.drop(2)
      
      net_dev.each do |line|
        parts = line.split
        interface = parts[0].gsub(':', '')
        
        next if interface == 'lo' # Skip loopback
        
        received = parts[1].to_i
        transmitted = parts[9].to_i
        
        networks << {
          interface: interface,
          received: received,
          transmitted: transmitted,
          received_mb: (received / (1024.0 * 1024)).round(2),
          transmitted_mb: (transmitted / (1024.0 * 1024)).round(2)
        }
      end
    end
    
    networks
  end
  
  # Get battery information (Termux specific)
  def get_battery_info
    battery = {
      level: nil,
      status: 'Unknown',
      health: 'Unknown',
      temperature: nil,
      plugged: 'Unknown'
    }
    
    # Try Termux API first
    begin
      if system('which termux-battery-status > /dev/null 2>&1')
        output = `termux-battery-status 2>/dev/null`
        if !output.empty?
          data = JSON.parse(output)
          battery[:level] = data['percentage']
          battery[:status] = data['status']
          battery[:health] = data['health']
          battery[:temperature] = data['temperature']
          battery[:plugged] = data['plugged']
          return battery
        end
      end
    rescue => e
      # Continue to fallback
    end
    
    # Fallback to /sys/class/power_supply
    if Dir.exist?('/sys/class/power_supply')
      Dir.glob('/sys/class/power_supply/*').each do |path|
        next unless File.directory?(path)
        
        type_file = File.join(path, 'type')
        next unless File.exist?(type_file)
        next unless File.read(type_file).strip == 'Battery'
        
        if File.exist?(File.join(path, 'capacity'))
          battery[:level] = File.read(File.join(path, 'capacity')).strip.to_i
        end
        
        if File.exist?(File.join(path, 'status'))
          battery[:status] = File.read(File.join(path, 'status')).strip
        end
        
        if File.exist?(File.join(path, 'health'))
          battery[:health] = File.read(File.join(path, 'health')).strip
        end
        
        if File.exist?(File.join(path, 'temp'))
          temp = File.read(File.join(path, 'temp')).strip.to_i
          battery[:temperature] = (temp / 10.0).round(1)
        end
      end
    end
    
    battery
  end
  
  # Get top processes by CPU
  def get_top_processes_cpu(limit = 5)
    processes = []
    
    begin
      ps_output = `ps aux --sort=-%cpu 2>/dev/null | head -n #{limit + 1}`
      
      ps_output.lines.drop(1).each do |line|
        parts = line.split(nil, 11)
        next if parts.size < 11
        
        processes << {
          user: parts[0],
          pid: parts[1],
          cpu: parts[2].to_f,
          mem: parts[3].to_f,
          command: parts[10].strip[0..50]
        }
      end
    rescue => e
      # Fallback to basic ps
      begin
        ps_output = `ps -eo pid,pcpu,pmem,comm --sort=-pcpu | head -n #{limit + 1} 2>/dev/null`
        ps_output.lines.drop(1).each do |line|
          parts = line.split(nil, 4)
          processes << {
            pid: parts[0],
            cpu: parts[1].to_f,
            mem: parts[2].to_f,
            command: parts[3].strip[0..50]
          }
        end
      rescue
        # Could not get process info
      end
    end
    
    processes
  end
  
  # Get top processes by memory
  def get_top_processes_mem(limit = 5)
    processes = []
    
    begin
      ps_output = `ps aux --sort=-%mem 2>/dev/null | head -n #{limit + 1}`
      
      ps_output.lines.drop(1).each do |line|
        parts = line.split(nil, 11)
        next if parts.size < 11
        
        processes << {
          user: parts[0],
          pid: parts[1],
          cpu: parts[2].to_f,
          mem: parts[3].to_f,
          command: parts[10].strip[0..50]
        }
      end
    rescue => e
      # Fallback
      begin
        ps_output = `ps -eo pid,pcpu,pmem,comm --sort=-pmem | head -n #{limit + 1} 2>/dev/null`
        ps_output.lines.drop(1).each do |line|
          parts = line.split(nil, 4)
          processes << {
            pid: parts[0],
            cpu: parts[1].to_f,
            mem: parts[2].to_f,
            command: parts[3].strip[0..50]
          }
        end
      rescue
        # Could not get process info
      end
    end
    
    processes
  end
  
  # Get system uptime
  def get_uptime
    if File.exist?('/proc/uptime')
      uptime_seconds = File.read('/proc/uptime').split[0].to_i
      
      days = uptime_seconds / 86400
      hours = (uptime_seconds % 86400) / 3600
      minutes = (uptime_seconds % 3600) / 60
      
      if days > 0
        "#{days}d #{hours}h #{minutes}m"
      elsif hours > 0
        "#{hours}h #{minutes}m"
      else
        "#{minutes}m"
      end
    else
      "Unknown"
    end
  end
  
  # Get load average
  def get_load_average
    if File.exist?('/proc/loadavg')
      loadavg = File.read('/proc/loadavg').split[0..2]
      "#{loadavg[0]} #{loadavg[1]} #{loadavg[2]}"
    else
      "N/A"
    end
  end
  
  # Get CPU temperature (if available)
  def get_cpu_temperature
    temp_paths = [
      '/sys/class/thermal/thermal_zone0/temp',
      '/sys/class/thermal/thermal_zone1/temp',
      '/sys/devices/virtual/thermal/thermal_zone0/temp'
    ]
    
    temp_paths.each do |path|
      if File.exist?(path)
        temp = File.read(path).strip.to_i
        return (temp / 1000.0).round(1)
      end
    end
    
    nil
  end
  
  # Display dashboard
  def display_dashboard
    clear_screen
    display_banner
    
    puts "\n#{Colors.colorize("[ SYSTEM OVERVIEW ]", Colors::BOLD + Colors::CYAN)}"
    puts Colors.colorize("─" * 70, Colors::CYAN)
    
    uptime = get_uptime
    loadavg = get_load_average
    
    puts "  #{Colors.colorize('Uptime:', Colors::YELLOW).ljust(25)} #{Colors.colorize(uptime, Colors::WHITE)}"
    puts "  #{Colors.colorize('Load Average:', Colors::YELLOW).ljust(25)} #{Colors.colorize(loadavg, Colors::WHITE)}"
    
    temp = get_cpu_temperature
    if temp
      temp_color = temp > 70 ? Colors::RED : (temp > 50 ? Colors::YELLOW : Colors::GREEN)
      puts "  #{Colors.colorize('CPU Temperature:', Colors::YELLOW).ljust(25)} #{Colors.colorize("#{temp}°C", temp_color)}"
    end
    
    # CPU Information
    puts "\n#{Colors.colorize("[ CPU INFORMATION ]", Colors::BOLD + Colors::CYAN)}"
    puts Colors.colorize("─" * 70, Colors::CYAN)
    
    cpu_info = get_cpu_info
    cpu_usage = get_cpu_usage
    
    puts "  #{Colors.colorize('Model:', Colors::YELLOW).ljust(25)} #{Colors.colorize(cpu_info[:model], Colors::WHITE)}"
    puts "  #{Colors.colorize('Cores:', Colors::YELLOW).ljust(25)} #{Colors.colorize(cpu_info[:cores].to_s, Colors::WHITE)}"
    if cpu_info[:frequency]
      puts "  #{Colors.colorize('Frequency:', Colors::YELLOW).ljust(25)} #{Colors.colorize(cpu_info[:frequency], Colors::WHITE)}"
    end
    
    puts "\n  #{Colors.colorize('Overall Usage:', Colors::YELLOW)}"
    puts "  #{ProgressBar.generate(cpu_usage)}"
    
    @history[:cpu] << cpu_usage
    @history[:cpu].shift if @history[:cpu].size > 20
    
    # Per-core usage
    puts "\n  #{Colors.colorize('Per-Core Usage:', Colors::YELLOW)}"
    cores = get_per_core_usage
    cores.each do |core|
      puts "  Core #{core[:core]}: #{ProgressBar.generate(core[:usage], 30)}"
    end
    
    # Memory Information
    puts "\n#{Colors.colorize("[ MEMORY INFORMATION ]", Colors::BOLD + Colors::CYAN)}"
    puts Colors.colorize("─" * 70, Colors::CYAN)
    
    memory = get_memory_info
    mem_usage_percent = memory[:total] > 0 ? ((memory[:used].to_f / memory[:total]) * 100).round(2) : 0
    
    puts "  #{Colors.colorize('Total RAM:', Colors::YELLOW).ljust(25)} #{Colors.colorize(format_bytes(memory[:total]), Colors::WHITE)}"
    puts "  #{Colors.colorize('Used:', Colors::YELLOW).ljust(25)} #{Colors.colorize(format_bytes(memory[:used]), Colors::WHITE)}"
    puts "  #{Colors.colorize('Free:', Colors::YELLOW).ljust(25)} #{Colors.colorize(format_bytes(memory[:free]), Colors::WHITE)}"
    puts "  #{Colors.colorize('Available:', Colors::YELLOW).ljust(25)} #{Colors.colorize(format_bytes(memory[:available]), Colors::WHITE)}"
    puts "  #{Colors.colorize('Cached:', Colors::YELLOW).ljust(25)} #{Colors.colorize(format_bytes(memory[:cached]), Colors::WHITE)}"
    
    puts "\n  #{Colors.colorize('RAM Usage:', Colors::YELLOW)}"
    puts "  #{ProgressBar.generate(mem_usage_percent)}"
    
    @history[:memory] << mem_usage_percent
    @history[:memory].shift if @history[:memory].size > 20
    
    # Swap information
    if memory[:swap_total] > 0
      swap_usage_percent = ((memory[:swap_used].to_f / memory[:swap_total]) * 100).round(2)
      puts "\n  #{Colors.colorize('Swap Usage:', Colors::YELLOW)}"
      puts "  Total: #{format_bytes(memory[:swap_total])} | Used: #{format_bytes(memory[:swap_used])}"
      puts "  #{ProgressBar.generate(swap_usage_percent)}"
    end
    
    # Disk Information
    puts "\n#{Colors.colorize("[ DISK USAGE ]", Colors::BOLD + Colors::CYAN)}"
    puts Colors.colorize("─" * 70, Colors::CYAN)
    
    disks = get_disk_usage
    if disks.any?
      disks.each do |disk|
        puts "\n  #{Colors.colorize(disk[:mount], Colors::YELLOW)} (#{disk[:filesystem]})"
        puts "  Size: #{disk[:size]} | Used: #{disk[:used]} | Available: #{disk[:available]}"
        puts "  #{ProgressBar.generate(disk[:usage])}"
      end
    else
      puts "  #{Colors.colorize('No disk information available', Colors::RED)}"
    end
    
    # Network Information
    puts "\n#{Colors.colorize("[ NETWORK STATISTICS ]", Colors::BOLD + Colors::CYAN)}"
    puts Colors.colorize("─" * 70, Colors::CYAN)
    
    networks = get_network_stats
    if networks.any?
      networks.each do |net|
        puts "\n  #{Colors.colorize(net[:interface], Colors::YELLOW)}"
        puts "  Received : #{Colors.colorize(net[:received_mb].to_s + ' MB', Colors::GREEN)}"
        puts "  Transmitted : #{Colors.colorize(net[:transmitted_mb].to_s + ' MB', Colors::CYAN)}"
      end
    else
      puts "  #{Colors.colorize('No network information available', Colors::RED)}"
    end
    
    # Battery Information
    battery = get_battery_info
    if battery[:level]
      puts "\n#{Colors.colorize("[ BATTERY STATUS ]", Colors::BOLD + Colors::CYAN)}"
      puts Colors.colorize("─" * 70, Colors::CYAN)
      
      battery_color = Colors.status_color(100 - battery[:level])
      
      puts "  #{Colors.colorize('Level:', Colors::YELLOW).ljust(25)} #{Colors.colorize("#{battery[:level]}%", battery_color)}"
      puts "  #{Colors.colorize('Status:', Colors::YELLOW).ljust(25)} #{Colors.colorize(battery[:status], Colors::WHITE)}"
      puts "  #{Colors.colorize('Health:', Colors::YELLOW).ljust(25)} #{Colors.colorize(battery[:health], Colors::WHITE)}"
      
      if battery[:temperature]
        puts "  #{Colors.colorize('Temperature:', Colors::YELLOW).ljust(25)} #{Colors.colorize("#{battery[:temperature]}°C", Colors::WHITE)}"
      end
      
      puts "\n  #{ProgressBar.generate(battery[:level])}"
    end
    
    # Top Processes
    puts "\n#{Colors.colorize("[ TOP PROCESSES - CPU ]", Colors::BOLD + Colors::CYAN)}"
    puts Colors.colorize("─" * 70, Colors::CYAN)
    
    top_cpu = get_top_processes_cpu(5)
    if top_cpu.any?
      puts "  #{"PID".ljust(8)} #{"CPU%".ljust(8)} #{"MEM%".ljust(8)} COMMAND"
      puts "  #{"-" * 70}"
      top_cpu.each do |proc|
        cpu_color = Colors.status_color(proc[:cpu])
        puts "  #{proc[:pid].to_s.ljust(8)} #{Colors.colorize(sprintf("%.1f", proc[:cpu]), cpu_color).ljust(15)} #{sprintf("%.1f", proc[:mem]).ljust(8)} #{proc[:command]}"
      end
    else
      puts "  #{Colors.colorize('Process information not available', Colors::RED)}"
    end
    
    puts "\n#{Colors.colorize("[ TOP PROCESSES - MEMORY ]", Colors::BOLD + Colors::CYAN)}"
    puts Colors.colorize("─" * 70, Colors::CYAN)
    
    top_mem = get_top_processes_mem(5)
    if top_mem.any?
      puts "  #{"PID".ljust(8)} #{"CPU%".ljust(8)} #{"MEM%".ljust(8)} COMMAND"
      puts "  #{"-" * 70}"
      top_mem.each do |proc|
        mem_color = Colors.status_color(proc[:mem])
        puts "  #{proc[:pid].to_s.ljust(8)} #{sprintf("%.1f", proc[:cpu]).ljust(8)} #{Colors.colorize(sprintf("%.1f", proc[:mem]), mem_color).ljust(15)} #{proc[:command]}"
      end
    else
      puts "  #{Colors.colorize('Process information not available', Colors::RED)}"
    end
    
    # Footer
    runtime = Time.now - @start_time
    puts "\n#{Colors.colorize("─" * 70, Colors::CYAN)}"
    puts "#{Colors.colorize("Monitoring Time: #{runtime.round(0)}s", Colors::DIM)} | #{Colors.colorize("Press Ctrl+C to exit", Colors::DIM)}"
    puts Colors.colorize("─" * 70, Colors::CYAN)
  end
  
  # Quick summary view
  def display_quick_summary
    cpu_usage = get_cpu_usage
    memory = get_memory_info
    mem_usage = memory[:total] > 0 ? ((memory[:used].to_f / memory[:total]) * 100).round(2) : 0
    disks = get_disk_usage
    
    puts "\n#{Colors.colorize("="*70, Colors::CYAN)}"
    puts Colors.colorize("QUICK SYSTEM SUMMARY", Colors::BOLD + Colors::GREEN).center(70)
    puts Colors.colorize("="*70, Colors::CYAN)
    
    puts "\n#{Colors.colorize("CPU Usage:", Colors::YELLOW)} #{ProgressBar.generate(cpu_usage, 30)}"
    puts "#{Colors.colorize("RAM Usage:", Colors::YELLOW)} #{ProgressBar.generate(mem_usage, 30)}"
    
    if disks.any?
      disk = disks.first
      puts "#{Colors.colorize("Disk Usage:", Colors::YELLOW)} #{ProgressBar.generate(disk[:usage], 30)}"
    end
    
    battery = get_battery_info
    if battery[:level]
      puts "#{Colors.colorize("Battery:", Colors::YELLOW)} #{ProgressBar.generate(battery[:level], 30)}"
    end
    
    puts "\n#{Colors.colorize("Uptime:", Colors::YELLOW)} #{get_uptime}"
    puts "#{Colors.colorize("Load Average:", Colors::YELLOW)} #{get_load_average}"
    
    puts Colors.colorize("="*70, Colors::CYAN)
  end
  
  # Export system stats to file
  def export_stats(filename = nil)
    filename ||= "system_stats_#{Time.now.strftime('%Y%m%d_%H%M%S')}.json"
    
    stats = {
      timestamp: Time.now.iso8601,
      uptime: get_uptime,
      load_average: get_load_average,
      cpu: {
        info: get_cpu_info,
        usage: get_cpu_usage,
        per_core: get_per_core_usage,
        temperature: get_cpu_temperature
      },
      memory: get_memory_info,
      disk: get_disk_usage,
      network: get_network_stats,
      battery: get_battery_info,
      top_processes_cpu: get_top_processes_cpu(10),
      top_processes_mem: get_top_processes_mem(10)
    }
    
    File.write(filename, JSON.pretty_generate(stats))
    puts Colors.colorize("\n[+] Stats exported to: #{filename}", Colors::GREEN)
  end
  
  # Main menu
  def display_menu
    puts "\n#{Colors.colorize("[ SYSTEM MONITOR MENU ]", Colors::BOLD + Colors::CYAN)}"
    puts Colors.colorize("="*70, Colors::CYAN)
    puts "  1. Real-Time Dashboard (Auto-Refresh)"
    puts "  2. Quick Summary"
    puts "  3. CPU Information"
    puts "  4. Memory Information"
    puts "  5. Disk Usage"
    puts "  6. Network Statistics"
    puts "  7. Battery Status"
    puts "  8. Top Processes"
    puts "  9. Export Stats to JSON"
    puts "  0. Exit"
    puts Colors.colorize("="*70, Colors::CYAN)
  end
  
  # Run real-time monitoring
  def run_realtime(refresh_interval = 2)
    puts Colors.colorize("\n[*] Starting real-time monitoring (Refresh: #{refresh_interval}s)", Colors::GREEN)
    puts Colors.colorize("[*] Press Ctrl+C to stop\n", Colors::YELLOW)
    
    sleep(2)
    
    loop do
      display_dashboard
      sleep(refresh_interval)
    end
  rescue Interrupt
    puts Colors.colorize("\n\n[!] Monitoring stopped", Colors::YELLOW)
  end
  
  # Interactive mode
  def run_interactive
    display_banner
    
    loop do
      display_menu
      print "\n#{Colors.colorize("└─>", Colors::GREEN)} Select option: "
      choice = gets.chomp
      
      case choice
      when "1"
        print "Enter refresh interval in seconds (default: 2): "
        interval = gets.chomp
        interval = interval.empty? ? 2 : interval.to_i
        run_realtime(interval)
        
      when "2"
        display_quick_summary
        
      when "3"
        clear_screen
        display_banner
        puts "\n#{Colors.colorize("[ CPU INFORMATION ]", Colors::BOLD + Colors::CYAN)}"
        puts Colors.colorize("─" * 70, Colors::CYAN)
        
        cpu_info = get_cpu_info
        cpu_usage = get_cpu_usage
        cores = get_per_core_usage
        temp = get_cpu_temperature
        
        puts "  Model: #{cpu_info[:model]}"
        puts "  Cores: #{cpu_info[:cores]}"
        puts "  Frequency: #{cpu_info[:frequency]}" if cpu_info[:frequency]
        puts "  Temperature: #{temp}°C" if temp
        puts "\n  Overall Usage: #{ProgressBar.generate(cpu_usage)}"
        
        puts "\n  Per-Core Usage:"
        cores.each do |core|
          puts "  Core #{core[:core]}: #{ProgressBar.generate(core[:usage], 30)}"
        end
        
      when "4"
        clear_screen
        display_banner
        puts "\n#{Colors.colorize("[ MEMORY INFORMATION ]", Colors::BOLD + Colors::CYAN)}"
        puts Colors.colorize("─" * 70, Colors::CYAN)
        
        memory = get_memory_info
        mem_usage = ((memory[:used].to_f / memory[:total]) * 100).round(2)
        
        puts "  Total RAM: #{format_bytes(memory[:total])}"
        puts "  Used: #{format_bytes(memory[:used])}"
        puts "  Free: #{format_bytes(memory[:free])}"
        puts "  Available: #{format_bytes(memory[:available])}"
        puts "  Cached: #{format_bytes(memory[:cached])}"
        puts "  Buffers: #{format_bytes(memory[:buffers])}"
        
        puts "\n  Usage: #{ProgressBar.generate(mem_usage)}"
        
        if memory[:swap_total] > 0
          swap_usage = ((memory[:swap_used].to_f / memory[:swap_total]) * 100).round(2)
          puts "\n  Swap Total: #{format_bytes(memory[:swap_total])}"
          puts "  Swap Used: #{format_bytes(memory[:swap_used])}"
          puts "  Swap Usage: #{ProgressBar.generate(swap_usage)}"
        end
        
      when "5"
        clear_screen
        display_banner
        puts "\n#{Colors.colorize("[ DISK USAGE ]", Colors::BOLD + Colors::CYAN)}"
        puts Colors.colorize("─" * 70, Colors::CYAN)
        
        disks = get_disk_usage
        disks.each do |disk|
          puts "\n  Mount: #{disk[:mount]}"
          puts "  Filesystem: #{disk[:filesystem]}"
          puts "  Size: #{disk[:size]} | Used: #{disk[:used]} | Available: #{disk[:available]}"
          puts "  #{ProgressBar.generate(disk[:usage])}"
        end
        
      when "6"
        clear_screen
        display_banner
        puts "\n#{Colors.colorize("[ NETWORK STATISTICS ]", Colors::BOLD + Colors::CYAN)}"
        puts Colors.colorize("─" * 70, Colors::CYAN)
        
        networks = get_network_stats
        networks.each do |net|
          puts "\n  Interface: #{net[:interface]}"
          puts "  Received: #{net[:received_mb]} MB (#{net[:received]} bytes)"
          puts "  Transmitted: #{net[:transmitted_mb]} MB (#{net[:transmitted]} bytes)"
        end
        
      when "7"
        clear_screen
        display_banner
        puts "\n#{Colors.colorize("[ BATTERY STATUS ]", Colors::BOLD + Colors::CYAN)}"
        puts Colors.colorize("─" * 70, Colors::CYAN)
        
        battery = get_battery_info
        if battery[:level]
          puts "  Level: #{battery[:level]}%"
          puts "  Status: #{battery[:status]}"
          puts "  Health: #{battery[:health]}"
          puts "  Temperature: #{battery[:temperature]}°C" if battery[:temperature]
          puts "  Plugged: #{battery[:plugged]}"
          puts "\n  #{ProgressBar.generate(battery[:level])}"
        else
          puts "  #{Colors.colorize('Battery information not available', Colors::RED)}"
        end
        
      when "8"
        clear_screen
        display_banner
        puts "\n#{Colors.colorize("[ TOP PROCESSES ]", Colors::BOLD + Colors::CYAN)}"
        puts Colors.colorize("─" * 70, Colors::CYAN)
        
        puts "\n  Top by CPU:"
        top_cpu = get_top_processes_cpu(10)
        puts "  #{"PID".ljust(8)} #{"CPU%".ljust(8)} #{"MEM%".ljust(8)} COMMAND"
        puts "  #{"-" * 70}"
        top_cpu.each do |proc|
          puts "  #{proc[:pid].to_s.ljust(8)} #{sprintf("%.1f", proc[:cpu]).ljust(8)} #{sprintf("%.1f", proc[:mem]).ljust(8)} #{proc[:command]}"
        end
        
        puts "\n  Top by Memory:"
        top_mem = get_top_processes_mem(10)
        puts "  #{"PID".ljust(8)} #{"CPU%".ljust(8)} #{"MEM%".ljust(8)} COMMAND"
        puts "  #{"-" * 70}"
        top_mem.each do |proc|
          puts "  #{proc[:pid].to_s.ljust(8)} #{sprintf("%.1f", proc[:cpu]).ljust(8)} #{sprintf("%.1f", proc[:mem]).ljust(8)} #{proc[:command]}"
        end
        
      when "9"
        export_stats
        
      when "0"
        puts Colors.colorize("\n[+] Thank you for using System Monitor!", Colors::GREEN)
        exit(0)
        
      else
        puts Colors.colorize("[-] Invalid option", Colors::RED)
      end
      
      puts "\n#{Colors.colorize("Press Enter to continue...", Colors::YELLOW)}"
      gets
    end
  end
end

# ============================================================
# Program Entry Point
# ============================================================

if __FILE__ == $0
  begin
    monitor = SystemMonitor.new
    
    if ARGV.include?('--realtime') || ARGV.include?('-r')
      interval = ARGV.include?('--interval') ? ARGV[ARGV.index('--interval') + 1].to_i : 2
      monitor.run_realtime(interval)
    elsif ARGV.include?('--summary') || ARGV.include?('-s')
      monitor.display_quick_summary
    elsif ARGV.include?('--export') || ARGV.include?('-e')
      monitor.export_stats
    elsif ARGV.include?('--help') || ARGV.include?('-h')
      puts <<-HELP

#{Colors.colorize("SYSTEM MONITOR - Help", Colors::BOLD + Colors::GREEN)}
#{Colors.colorize("="*70, Colors::CYAN)}

Usage: ruby system_monitor.rb [OPTIONS]

Options:
  -r, --realtime              Start real-time monitoring
      --interval SECONDS      Set refresh interval (default: 2)
  -s, --summary              Show quick summary
  -e, --export               Export stats to JSON
  -h, --help                 Show this help message

Examples:
  ruby system_monitor.rb                    # Interactive menu
  ruby system_monitor.rb --realtime         # Real-time monitoring
  ruby system_monitor.rb -r --interval 5    # Monitor with 5s refresh
  ruby system_monitor.rb --summary          # Quick summary
  ruby system_monitor.rb --export           # Export to JSON

#{Colors.colorize("="*70, Colors::CYAN)}

      HELP
    else
      monitor.run_interactive
    end
    
  rescue Interrupt
    puts Colors.colorize("\n\n[!] Program interrupted by user", Colors::YELLOW)
    exit(0)
  rescue => e
    puts Colors.colorize("\n[!] Error: #{e.message}", Colors::RED)
    puts e.backtrace if ENV['DEBUG']
    exit(1)
  end
end
