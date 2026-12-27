# Eye for Italy, January 2027, issue #1: eight blog posts, the Magnifico 1492 exhibition featured until 1 March 2027.
# Each story has its own title, label and summary for the newsletter page; the photo, author and reading time come from
# the blog post. Frozen here so later edits elsewhere can't change what this migration does. Skipped if the issue
# exists; a story whose blog post is missing is left out.
class AddFirstNewsletterIssue < ActiveRecord::Migration[8.1]
  class Issue < ActiveRecord::Base
    self.table_name = "newsletter_issues"
  end

  class Story < ActiveRecord::Base
    self.table_name = "newsletter_issue_stories"
  end

  class Post < ActiveRecord::Base
    self.table_name = "blog_posts"
  end

  STORIES = [
    [ "magnifico-1492-palazzo-pitti-lorenzo-medici", "Florence · Art & exhibitions",
      "Magnifico 1492: Lorenzo de’ Medici’s lost collection comes home",
      "More than 100 treasures from the Medici house are back together at Palazzo Pitti, including Uccello’s three " \
      "Battle of San Romano panels, side by side for the first time since 1816. The post ends with a one-day Medici " \
      "walk through Florence." ],
    [ "papal-gardens-day-trips-from-rome", "Rome · Gardens", "Gardens fit for popes and cardinals",
      "Four green escapes from Rome, from the Pope’s own backyard to the fountains of Villa d’Este." ],
    [ "music-of-st-peters-basilica", "Vatican · Music", "The music of St Peter’s Basilica",
      "Palestrina, Benevoli and Corelli, and where to hear the Cappella Giulia sing today." ],
    [ "eremito-vacation-for-the-soul-umbria", "Umbria · Slow travel", "Eremito: a vacation for the soul",
      "Stone cells, no wi-fi and dinner in total silence, in a 14th-century hermitage on Monte Peglia." ],
    [ "venetian-lagoon-wineries", "Venice · Wine", "The wineries of the Venetian Lagoon",
      "Dorona, the golden grape of the Republic, grows again in salty sand on Mazzorbo." ],
    [ "tenuta-vannulo-best-buffalo-mozzarella", "Campania · Food", "Tenuta Vannulo: Italy’s best buffalo mozzarella",
      "A family farm near the temples of Paestum, where the cheese sells out by lunch." ],
    [ "best-masserie-in-puglia", "Puglia · Where to stay", "The art of staying in Puglia: 6 masserie",
      "Fortified farm estates among ancient olive groves, from a 16th-century tower to a modern retreat." ],
    [ "pompeii-day-trip-from-rome-by-train", "Rome · Day trips", "Pompeii in a day from Rome, by train",
      "A private driver, a local archaeologist and five ways to extend the day, from Vesuvius to Capri." ]
  ].freeze

  def up
    return say("issue #1: already exists, skipped") if Issue.exists?(number: 1)

    issue = Issue.create!(number: 1, month: Date.new(2027, 1, 1), featured_until: Date.new(2027, 3, 1), status: "published")
    STORIES.each_with_index do |(slug, label, title, summary), position|
      post = Post.find_by(slug:) or next say("#{slug}: no blog post, story left out")
      Story.create!(newsletter_issue_id: issue.id, blog_post_id: post.id, position: position + 1, label:, title:, summary:)
    end
    say "issue #1: added with #{Story.where(newsletter_issue_id: issue.id).count} stories"
  end

  def down
    issue = Issue.find_by(number: 1) or return
    Story.where(newsletter_issue_id: issue.id).delete_all
    issue.delete
  end
end
