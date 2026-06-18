require 'open3'
require 'fileutils'

# Demo mode video recording – screen-captures the browser window per
# scenario via ffmpeg's `gdigrab` input (Windows only). Opt-in on top of
# Demo mode since it adds an external ffmpeg dependency: requires both
# DEMO=true and DEMO_RECORD=true. No-ops otherwise, and fails soft (warns
# once, disables itself for the rest of the run) if ffmpeg isn't on PATH.
module Video
  VIDEO_DIR = File.expand_path('../../../reports/videos', __FILE__)

  def self.enabled?
    Demo.enabled? && ENV['DEMO_RECORD'] == 'true' && !@disabled
  end

  def self.start(scenario)
    return unless enabled?

    FileUtils.mkdir_p(VIDEO_DIR)
    tmp_path = File.join(VIDEO_DIR, "tmp_#{Time.now.to_i}_#{rand(1000)}.mp4")

    window = Capybara.current_session.driver.browser.manage.window
    pos = window.position
    size = window.size

    cmd = [
      'ffmpeg', '-y',
      '-f', 'gdigrab',
      '-framerate', '30',
      '-offset_x', pos.x.to_s,
      '-offset_y', pos.y.to_s,
      '-video_size', "#{size.width}x#{size.height}",
      '-i', 'desktop',
      '-pix_fmt', 'yuv420p',
      '-vcodec', 'libx264',
      '-preset', 'ultrafast',
      tmp_path
    ]

    stdin, _stdout, _stderr, wait_thr = Open3.popen3(*cmd)
    example_row = Demo.example_row_number(scenario.location.file, scenario.location.line)
    @io = { stdin: stdin, wait_thr: wait_thr, tmp_path: tmp_path, scenario_name: scenario.name, example_row: example_row }

    sleep 0.5
  rescue Errno::ENOENT
    warn 'Demo mode: ffmpeg not found on PATH - video recording disabled for this run.'
    @disabled = true
    @io = nil
  end

  def self.stop(_scenario)
    return unless @io

    io = @io
    @io = nil

    begin
      io[:stdin].puts('q')
      io[:stdin].close
    rescue IOError, Errno::EPIPE
      # ffmpeg may have already exited
    end

    unless io[:wait_thr].join(5)
      Process.kill('KILL', io[:wait_thr].pid)
    end

    safe_name = io[:scenario_name].gsub(/[^0-9A-Za-z.\-]/, '_')[0, 100]
    suffix = io[:example_row] ? "_Example#{io[:example_row]}" : ''
    final_path = File.join(VIDEO_DIR, "#{Time.now.strftime('%Y%m%d_%H%M%S')}_#{safe_name}#{suffix}.mp4")
    FileUtils.mv(io[:tmp_path], final_path) if File.exist?(io[:tmp_path])
  rescue StandardError => e
    warn "Demo mode: failed to finalize video recording: #{e.message}"
  end
end
