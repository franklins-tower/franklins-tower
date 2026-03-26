class ActivityLog < ApplicationRecord
  ICONS = {
    sentry_received:  "🔔",
    triage_started:   "🔍",
    triage_done:      "✅",
    pr_opened:        "🔀",
    review_received:  "💬",
    review_done:      "✅",
    pr_merged:        "🎉",
    pr_closed:        "🚫",
    ci_failure:       "❌",
    comment_received: "💬",
    comment_done:     "✅"
  }.freeze

  after_create_commit :broadcast_to_dashboard

  def self.record(event_type, title, status: "done", **attrs)
    create!(event_type: event_type.to_s, title: title, status: status, **attrs)
  rescue => e
    Rails.logger.error("[ActivityLog] failed to record #{event_type}: #{e.message}")
    nil
  end

  def icon
    ICONS.fetch(event_type.to_sym, "•")
  end

  private

  def broadcast_to_dashboard
    html = ApplicationController.render(
      partial: "dashboard/activity_log",
      locals: { activity_log: self }
    )
    ActionCable.server.broadcast("dashboard_feed", { html: html })
  rescue => e
    Rails.logger.error("[ActivityLog] broadcast failed: #{e.message}")
  end
end
