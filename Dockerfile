FROM ruby:3.4.9

RUN apt-get update -qq && apt-get install -y libpq-dev

ADD . /uptime_monitor
WORKDIR /uptime_monitor
RUN bundle install

EXPOSE 3000
CMD ["bundle", "exec", "rails", "server", "-p", "3000", "-b", "0.0.0.0"]

