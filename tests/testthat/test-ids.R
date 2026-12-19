large_ids <- c(300000000000000, 312345678901234, 899999999999999)
large_strings <- c("300000000000000", "312345678901234", "899999999999999")

test_that("large numeric ids never use scientific notation", {
  expect_identical(oddsapiio:::oa_id_string(large_ids), large_strings)
  expect_identical(oddsapiio:::oa_id_string("312345678901234"), "312345678901234")
  expect_identical(oddsapiio:::oa_id_string(c("12", "123")), c("12", "123"))
  expect_identical(oddsapiio:::oa_id_string(45L), "45")

  for (i in seq_along(large_ids)) {
    expect_identical(oddsapiio:::oa_id_path("participants", large_ids[i]),
                     paste0("participants/", large_strings[i]))
  }
  expect_identical(oddsapiio:::oa_collapse(large_ids), paste(large_strings, collapse = ","))
})

test_that("large ids reach the request URL in full", {
  log <- mock_api('{"id":300000000000000,"name":"Chelsea","sport":"football"}')
  oa_participant(300000000000000, api_key = "k")
  expect_match(last_url(log), "/v3/participants/300000000000000?", fixed = TRUE)

  log <- mock_api('{"id":312345678901234,"home":"A","away":"B","status":"live"}')
  oa_event(312345678901234, api_key = "k")
  expect_match(last_url(log), "/v3/events/312345678901234?", fixed = TRUE)

  log <- mock_api("[]")
  oa_multi_odds(large_ids, "Bet365", api_key = "k")
  expect_match(last_url(log), paste0("eventIds=", paste(large_strings, collapse = ",")),
               fixed = TRUE)
})
